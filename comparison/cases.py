"""Write a rendering, what goes into it and what Jinja makes of it, as JSON.

A case has the settings of the environment, the templates, the data, and the
text or the error that Jinja gives. The class JinjaCase of the package
Jinja-Comparison reads the same format.
"""
import re
import types
from collections import abc

import jinja2
import jinja2.runtime
from jinja2.defaults import DEFAULT_FILTERS, DEFAULT_NAMESPACE, DEFAULT_POLICIES, DEFAULT_TESTS
from markupsafe import Markup

SYNTAX = {
    "block_start_string": "{%",
    "block_end_string": "%}",
    "variable_start_string": "{{",
    "variable_end_string": "}}",
    "comment_start_string": "{#",
    "comment_end_string": "#}",
    "line_statement_prefix": None,
    "line_comment_prefix": None,
    "trim_blocks": False,
    "lstrip_blocks": False,
    "newline_sequence": "\n",
    "keep_trailing_newline": False,
}


class CannotWrite(Exception):
    """Something that only exists in Python."""


def encoded(value, open_values=()):
    """Answer the value as JSON. What JSON does not have is an object with one key."""
    if any(value is each for each in open_values):
        raise CannotWrite("a value that holds itself")
    inner = (*open_values, value)
    if value is None or isinstance(value, bool):
        return value
    if type(value) is int:
        return value if abs(value) < 2**53 else {"int": str(value)}
    if type(value) is float:
        return {"float": repr(value)}
    if type(value) is str:
        return value
    if type(value) is Markup:
        return {"markup": str(value)}
    if type(value) is list:
        return [encoded(each, inner) for each in value]
    if type(value) is tuple:
        return {"tuple": [encoded(each, inner) for each in value]}
    if type(value) in (set, frozenset):
        return {"set": [encoded(each, inner) for each in value]}
    if type(value) is dict:
        return {"dict": [[encoded(k, inner), encoded(v, inner)] for k, v in value.items()]}
    if type(value) is range:
        return {"range": [value.start, value.stop, value.step]}
    plain = getattr(type(value), "encoded_for_cases", None)
    if plain:
        return plain(value)
    if isinstance(value, abc.Mapping):
        return encoded(dict(value), inner)
    if isinstance(value, types.FunctionType) and value.__qualname__.startswith("_make_new_"):
        around = next(each.cell_contents for each in value.__closure__)
        return {"newstyle": [value.__name__, encoded(around)]}
    if isinstance(value, types.FunctionType):
        return {"function": f"{value.__module__.rpartition('.')[2]}.{value.__qualname__}"}
    if type(value).__module__.rpartition(".")[2].startswith("test_"):
        return {"object": type(value).__qualname__, "attributes": attributes(value, inner)}
    raise CannotWrite(f"{type(value).__name__} of Python")


def attributes(value, open_values):
    fields = value._asdict() if hasattr(type(value), "_asdict") else getattr(value, "__dict__", {})
    return {name: encoded(each, open_values) for name, each in fields.items()}


def added(current, default):
    """Answer what a test has put into the filters, the tests or the globals."""
    return {name: value for name, value in current.items() if name not in default or default[name] is not value}


def settings(environment, names):
    """Answer what differs from a new environment."""
    for each in "code_generator_class", "context_class":
        if getattr(type(environment), each) is not getattr(environment, each) or getattr(environment, each) is not getattr(jinja2.Environment, each):
            raise CannotWrite("a class of Python in the place of one of Jinja")
    changed = {name for name, value in environment.policies.items() if DEFAULT_POLICIES[name] != value} - {"ext.i18n.trimmed"}
    if changed:
        raise CannotWrite("a setting of a filter for all templates: " + ", ".join(sorted(changed)))
    found = {name: getattr(environment, name) for name, default in SYNTAX.items() if getattr(environment, name) != default}
    if callable(environment.autoescape):
        found["autoescape"] = {"names": {n: bool(environment.autoescape(n)) for n in names}, "string": bool(environment.autoescape(None))}
    else:
        found["autoescape"] = bool(environment.autoescape)
    if environment.undefined is not jinja2.Undefined:
        if getattr(jinja2.runtime, environment.undefined.__name__, None) is not environment.undefined:
            raise CannotWrite("a class for undefined values made in Python")
        found["undefined"] = environment.undefined.__name__
    if environment.finalize:
        found["finalize"] = encoded(environment.finalize)
    if environment.extensions:
        kinds = [type(each) for each in sorted(environment.extensions.values(), key=lambda e: e.priority)]
        for kind in kinds:
            if kind.__module__ != "jinja2.ext":
                raise CannotWrite("an extension made in Python")
        found["extensions"] = sorted(kind.__name__ for kind in kinds)
        if getattr(environment, "newstyle_gettext", False):
            found["newstyle_gettext"] = True
        if environment.policies["ext.i18n.trimmed"]:
            found["trimmed"] = True
    if environment.sandboxed:
        if environment.intercepted_binops or environment.intercepted_unops:
            raise CannotWrite("operators that a class of Python takes over")
        found["sandbox"] = type(environment).__name__
        if type(environment).__module__ != "jinja2.sandbox":
            raise CannotWrite("a sandbox made in Python")
    for kind, default in ("filters", DEFAULT_FILTERS), ("tests", DEFAULT_TESTS):
        functions = added(getattr(environment, kind), default)
        if functions:
            found[kind] = {name: encoded(value) for name, value in functions.items()}
    return found


def all_globals(environment, template_globals):
    """Answer what a program has added to the globals of the environment and of the template."""
    values = added({**environment.globals, **(template_globals or {})}, DEFAULT_NAMESPACE)
    if environment.sandboxed:
        values.pop("range", None)
    return values


def data(values, texts):
    """Answer the variables. One that can not be written is dropped when no template has its name."""
    pairs = []
    for name, value in values.items():
        try:
            pairs.append([name, encoded(value)])
        except CannotWrite:
            if any(re.search(rf"\b{re.escape(name)}\b", text) for text in texts):
                raise
    return {"dict": pairs}


def failure(error):
    """Answer an error by the name of its class, with its text and its line."""
    found = {"error": type(error).__name__, "message": str(getattr(error, "message", None) or error)}
    if isinstance(error, jinja2.TemplateSyntaxError):
        found["line"] = error.lineno
    return found
