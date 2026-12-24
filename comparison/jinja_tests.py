"""Take the cases out of the tests of Jinja.

    pytest -p jinja_tests FOLDER/tests --cases=FILE

Each test of Jinja runs as it is. What it renders, and what comes out, is
written to the file. A test is left out when nothing in it can be done without
Python: the file has its name and the reason.
"""
import functools
import itertools
import json
import re
from collections import abc

import jinja2
import pytest
from jinja2.environment import Environment, Template, TemplateExpression

import cases

LEFT_OUT = {
    r"test_async(_filters)?\.py": "the asynchronous part of Jinja",
    r"test_bytecode_cache\.py": "the cache for the bytecode of Python",
    r"test_nativetypes\.py": "the environment that answers objects of Python instead of a text",
    r"test_idtracking\.py": "the inside of the compiler",
    r"test_pickle\.py": "pickle",
    r"test_nodes\.py": "the inside of the compiler",
    r"test_compile\.py": "the code in Python that the compiler makes",
    r"test_api\.py::test_overlay_enable_async": "the asynchronous part of Jinja",
    r"test_ext\.py::TestExtensions::test_(identifier|rebinding|extension_ordering)": "the interface in Python of extensions",
    r"test_lexnparse\.py::TestTokenStream": "the inside of the lexer",
    r"test_lexnparse\.py::TestLexer::test_(operators|lineno_with_strip)": "the inside of the lexer",
    r"test_loader\.py::(test_package|test_pep_451)": "templates in a package of Python",
    r"test_loader\.py::TestModuleLoader": "templates compiled to modules of Python",
    r"test_loader\.py::TestLoaders::test_split_template_path": "the inside of a loader",
    r"test_debug\.py::TestDebug::test_(regular_syntax_error|pickleable_syntax_error|local_extraction)": "the stack of Python",
    r"test_runtime\.py::test_undefined_(copy|deepcopy|pickle)": "copies and pickles of Python objects",
    r"test_utils\.py::(test_pickle_missing|test_copy_missing|test_missing|test_consume)": "helpers of the inside of Jinja",
    r"test_utils\.py::(TestLRUCache|TestHelpers::test_object_type_repr)": "helpers of the inside of Jinja",
}

# These call an object of Jinja from Python, without a template. Tests in Pharo do the same with ours.
DIRECT = {
    r"test_api\.py::TestExtendedAPI::test_cycler",
    r"test_api\.py::TestUndefined::test_(undefined_and_special_attributes|undefined_attribute_error|none_gives_proper_error|object_repr)",
    r"test_ext\.py::TestNewstyleInternationalization::test_num_called_num",
    r"test_filters\.py::TestFilter::test_filter_calling",
    r"test_regression\.py::TestBug::test_(grouper_repr|markup_and_chainable_undefined)",
    r"test_runtime\.py::test_loopcontext",
    r"test_tests\.py::test_is_(filter|test)",
    r"test_utils\.py::Test(EscapeUrlizeTarget|LoremIpsum|Helpers::test_autoescape_select)",
}
LEFT_OUT.update(dict.fromkeys(DIRECT, "no template: the test calls an object of Jinja from Python"))

found = []
sources = {}
current = {"name": None, "depth": 0, "reasons": [], "count": 0}


def note(environment, name, source, kind, template_globals, context, outcome):
    if current["name"] is None:
        return
    current["count"] += 1
    templates = {}
    loader = environment.loader
    try:
        if name is not None and not isinstance(name, str):
            raise cases.CannotWrite("a template asked for with something else than one name")
        if loader is not None:
            for each in reachable(environment):
                templates[each] = loader.get_source(environment, each)[0]
        texts = [source or "", *templates.values()]
        names = set(templates) | ({name} if name else set())
        case = {
            "test": current["name"],
            "number": current["count"],
            "kind": kind,
            "environment": cases.settings(environment, sorted(names)),
            "templates": templates,
            "name": name,
            "source": source,
            "globals": cases.data(cases.all_globals(environment, template_globals), texts),
            "data": cases.data(context, texts),
            "result": outcome(),
        }
        json.dumps(case)
    except cases.CannotWrite as reason:
        current["reasons"].append(str(reason))
    else:
        found.append(case)


def reachable(environment):
    try:
        return environment.loader.list_templates()
    except TypeError:
        raise cases.CannotWrite("a loader that can not list its templates") from None


def recording(kind, class_, selector, describe):
    original = getattr(class_, selector)

    @functools.wraps(original)
    def replacement(self, *args, **kwargs):
        if current["depth"]:
            return original(self, *args, **kwargs)
        current["depth"] += 1
        try:
            kwargs = {name: Repeated.of(value) for name, value in kwargs.items()}
            described = describe(self, *args, **kwargs)
            before = snapshot(described)
            try:
                result = original(self, *args, **kwargs)
            except Exception as error:
                failure = cases.failure(error)
                note(*before, lambda: failure)
                raise
            if kind == "render":
                note(*before, lambda: {"text": result})
            elif kind == "expression":
                note(*before, lambda: {"value": cases.encoded(result)})
            else:
                note(*before, lambda: {"compiled": True})
            return result
        finally:
            current["depth"] -= 1

    setattr(class_, selector, replacement)


class Repeated:
    """An iterator of a test, whose elements are read ahead so that they can be written."""

    def __init__(self, elements):
        self.elements = elements
        self.next = iter(elements).__next__

    @classmethod
    def of(cls, value):
        if isinstance(value, itertools.groupby):
            return cls([(key, list(group)) for key, group in value])
        if isinstance(value, abc.Iterator) and type(value).__module__ in ("builtins", "itertools"):
            return cls(list(value))
        return value

    def __iter__(self):
        return self

    def __next__(self):
        return self.next()

    def encoded_for_cases(self):
        return {"iterator": [cases.encoded(each) for each in self.elements]}


class Unwritable:
    """Data that can not be written. The reason is given when the case is."""

    def __init__(self, reason):
        self.reason = reason

    def encoded_for_cases(self):
        raise cases.CannotWrite(self.reason)


class Written:
    """Data as it was before the rendering, which can change it."""

    def __init__(self, value):
        self.value = value

    def encoded_for_cases(self):
        return self.value


def snapshot(described):
    environment, name, source, kind, template_globals, context = described
    copy = {}
    for key, value in context.items():
        try:
            copy[key] = Written(cases.encoded(value))
        except cases.CannotWrite as reason:
            copy[key] = Unwritable(str(reason))
    return environment, name, source, kind, template_globals, copy


def of_render(template, *args, **kwargs):
    source = sources.get(id(template.root_render_func.__code__))
    return template.environment, template.name, source, "render", template.globals, dict(*args, **kwargs)


def of_expression(expression, *args, **kwargs):
    template = expression._template
    return template.environment, None, expression.jinja_source, "expression", template.globals, dict(*args, **kwargs)


def install():
    compile_ = Environment.compile

    def compile_and_keep(self, source, name=None, *args, **kwargs):
        code = compile_(self, source, name, *args, **kwargs)
        if isinstance(source, str) and not isinstance(code, str):
            sources[id(code)] = source
            keep.append(code)
        return code

    keep = []
    Environment.compile = compile_and_keep
    from_code = Template.from_code.__func__

    def from_code_and_keep(cls, environment, code, *args, **kwargs):
        template = from_code(cls, environment, code, *args, **kwargs)
        sources[id(template.root_render_func.__code__)] = sources.get(id(code))
        keep.append(template)
        return template

    Template.from_code = classmethod(from_code_and_keep)
    recording("compile", Environment, "from_string", lambda self, source, *a, **k: (self, None, source, "compile", None, {}))
    recording("parse", Environment, "parse", lambda self, source, *a, **k: (self, None, source, "parse", None, {}))
    recording("compile", Environment, "get_template", lambda self, name, *a, **k: (self, name, None, "compile", None, {}))
    recording("compile", Environment, "select_template", lambda self, names, *a, **k: (self, names, None, "compile", None, {}))
    compile_expression = Environment.compile_expression

    @functools.wraps(compile_expression)
    def compile_and_name(self, source, *args, **kwargs):
        expression = compile_expression(self, source, *args, **kwargs)
        expression.jinja_source = source
        return expression

    Environment.compile_expression = compile_and_name
    recording("compile-expression", Environment, "compile_expression", lambda self, source, *a, **k: (self, None, source, "compile-expression", None, {}))
    recording("render", Template, "render", of_render)
    recording("expression", TemplateExpression, "__call__", of_expression)


def pytest_addoption(parser):
    parser.addoption("--cases")


def pytest_configure(config):
    install()


tests = {}


@pytest.hookimpl(hookwrapper=True)
def pytest_runtest_call(item):
    name = re.sub(r"^.*?(test_\w+\.py)", r"\1", item.nodeid)
    reason = next((why for pattern, why in LEFT_OUT.items() if re.match(pattern, name)), None)
    current.update(name=None if reason else name, depth=0, reasons=[], count=0)
    before = len(found)
    yield
    if any("compiled" not in case["result"] for case in found[before:]):
        found[before:] = [case for case in found[before:] if "compiled" not in case["result"]]
    tests[name] = {"cases": len(found) - before, "reasons": sorted(set(current["reasons"])) if not reason else [reason]}
    current["name"] = None


def pytest_sessionfinish(session):
    silent = [name for name, each in tests.items() if not each["cases"] and not each["reasons"]]
    if silent:
        raise pytest.UsageError("tests without a case and without a reason: " + ", ".join(silent))
    with open(session.config.getoption("--cases"), "w", encoding="utf-8") as file:
        json.dump({"tests": tests, "cases": found}, file, ensure_ascii=False, indent=1)
