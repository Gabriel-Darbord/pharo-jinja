"""Write random templates with random data, and what Jinja makes of them.

    python random_templates.py COUNT FILE [--seed=N]

The file has a case on each line, in the format of cases.py. The templates come
from a grammar with all statements, operators, filters and tests. Most of them
fit the data, so that they write something. Some do not, and some are broken on
purpose.
"""
import argparse
import functools
import json
import random
import re
import sys

from jinja2 import DictLoader
from jinja2.sandbox import ImmutableSandboxedEnvironment, SandboxedEnvironment
from markupsafe import Markup
import jinja2
import jinja2.filters

import cases

ADDRESS = re.compile("0x[0-9a-f]{9}|[0-9a-f]{9}x0", re.I)
measured_addresses = []

WORDS = ["", "a", "Tea", "hello world", "foo bar baz", "UPPER case", "x,y,z", "  spaces  ", "line one\nline two\n\nlast", "<b>bold</b> & \"q\"", "it's", "42", "-7", "3.14", "0x1f", "1e3", "café", "straße", "ǅungla", "日本語 テキスト", "🎉 party", "ΑΣ", "tab\tend", "a_b-c.d", "http://example.com/a?b=c&d=e", "see www.example.org, or (https://jinja.pocoo.org).", "me@example.com", "%s and %d", "{} {0}", "&amp;lt;", "None", "a/b c?d", "\\n", "é", "x" * 30, "The quick brown fox jumps over the lazy dog and runs away from the angry bear"]
NUMBERS = [0, 1, 2, 3, 5, 7, 10, -1, -3, 42, 100, 255, 1000, 123456789, 2**31, 10**20, -(2**65)]
FLOATS = [0.0, 0.5, 1.0, 1.5, 2.5, -0.5, -2.75, 3.14159, 1e3, 1e16, 1e22, 1.5e-5, 123456.789, 0.1, 1e100, -0.0]
NAMES = ["name", "age", "city", "key", "title", "x", "y"]


class Data:
    """Random values, by kind."""

    def __init__(self, rng):
        self.rng = rng

    def int(self):
        return self.rng.choice(NUMBERS) if self.rng.random() < 0.3 else self.rng.randint(-5, 20)

    def float(self):
        return self.rng.choice(FLOATS)

    def str(self):
        return self.rng.choice(WORDS)

    def bool(self):
        return self.rng.random() < 0.5

    def scalar(self):
        return self.rng.choice([self.int, self.int, self.float, self.str, self.str, self.str, self.bool, lambda: None, lambda: Markup(self.str())])()

    def ints(self):
        return [self.int() for _ in range(self.rng.randint(0, 6))]

    def strs(self):
        return [self.str() for _ in range(self.rng.randint(0, 6))]

    def mixed(self):
        return [self.scalar() for _ in range(self.rng.randint(0, 5))]

    def record(self):
        return {"name": self.str(), "age": self.rng.randint(0, 5), "city": self.rng.choice(["Paris", "Lyon", "paris", "Oslo"]), "tags": self.strs()[:3]}

    def records(self):
        return [self.record() for _ in range(self.rng.randint(0, 5))]

    def dict(self):
        return {self.rng.choice(NAMES): self.scalar() for _ in range(self.rng.randint(0, 5))}

    def any(self):
        return self.rng.choice([self.scalar, self.ints, self.strs, self.mixed, self.dict, self.records, lambda: tuple(self.mixed()), lambda: [self.ints(), self.dict()]])()

    def all(self):
        return {"n": self.int(), "m": self.int(), "f": self.float(), "s": self.str(), "t": self.str(), "b": self.bool(), "html": Markup(self.str()), "ints": self.ints(), "strs": self.strs(), "mixed": self.mixed(), "pair": (self.int(), self.str()), "user": self.record(), "users": self.records(), "d": self.dict(), "any": self.any(), "nothing": None, "nested": [[self.int(), self.str()] for _ in range(self.rng.randint(0, 3))]}


VARIABLES = {
    "int": ["n", "m", "user.age", "ints[0]", "pair[0]"],
    "float": ["f"],
    "str": ["s", "t", "html", "user.name", "user['city']", "strs[0]", "pair[1]"],
    "bool": ["b"],
    "ints": ["ints"],
    "strs": ["strs", "user.tags"],
    "mixed": ["mixed", "pair", "nested"],
    "records": ["users"],
    "dict": ["d", "user"],
    "any": ["any", "nothing", "missing", "user.missing", "d.x", "d['key']", "missing"],
}
KINDS = list(VARIABLES)
LISTS = ["ints", "strs", "mixed", "records"]
TESTS = ["boolean", "callable", "defined", "escaped", "even", "false", "filter", "float", "integer", "iterable", "lower", "mapping", "none", "number", "odd", "sequence", "string", "test", "true", "undefined", "upper"]
COMPARING = ["eq", "equalto", "==", "ne", "!=", "sameas"]
ORDERING = ["lt", "lessthan", "<", "le", "<=", "gt", "greaterthan", ">", "ge", ">="]
PLAIN_FILTERS = ["abs", "capitalize", "count", "e", "escape", "first", "float", "forceescape", "int", "items", "last", "length", "list", "lower", "pprint", "reverse", "safe", "sort", "string", "striptags", "sum", "title", "tojson", "trim", "unique", "upper", "urlencode", "urlize", "wordcount", "xmlattr", "max", "min", "dictsort", "filesizeformat"]


class Grammar:
    """Random source for one template."""

    def __init__(self, rng, syntax, odd=0.04):
        self.rng = rng
        self.syntax = syntax
        self.odd = odd
        self.scope = [[]]
        self.macros = []
        self.loops = 0
        self.captures = 0
        self.depth = 0
        self.names = 0
        self.nodes = 0

    # Helpers

    def chance(self, probability):
        return self.rng.random() < probability

    def pick(self, *choices):
        return self.rng.choice(choices)

    def quoted(self, text):
        quote = self.pick("'", '"')
        text = text.replace("\\", "\\\\").replace(quote, "\\" + quote).replace("\n", "\\n").replace("\t", "\\t")
        return quote + text + quote

    # Expressions

    def expression(self, kind="any", depth=3):
        self.nodes += 1
        if self.chance(self.odd):
            kind = self.rng.choice(KINDS)
        if depth <= 0:
            return self.leaf(kind)
        return getattr(self, "of_" + kind)(depth - 1)

    def base(self, kind, depth):
        """An expression that a dot or a bracket can follow."""
        text = self.expression(kind, depth)
        return text if re.fullmatch(r"[\w.]+|\(.*\)|'[^']*'", text) and not (text[0] == "(" and "|" in text) else f"({text})"

    def leaf(self, kind):
        known = [name for names in self.scope for name, its in names if its == kind or kind == "any"]
        if known and self.chance(0.5):
            return self.rng.choice(known)
        if self.chance(0.65):
            return self.rng.choice(VARIABLES[kind])
        return self.literal(kind)

    def literal(self, kind):
        rng = self.rng
        if kind == "int":
            return self.pick(str(rng.randint(0, 12)), str(rng.randint(0, 300)), "1_000", "0x1F", "0b101", "0o17")
        if kind == "float":
            return self.pick("1.5", "0.25", "2.0", "1e3", "2.5e-3", "10.0", "3.75")
        if kind == "str":
            return self.quoted(self.rng.choice(WORDS))
        if kind == "bool":
            return self.pick("true", "false", "True", "False")
        if kind == "any":
            return self.pick("none", "None", self.literal("int"), self.literal("str"), self.literal("mixed"))
        if kind == "dict":
            return "{" + ", ".join(f"{self.quoted(rng.choice(NAMES))}: {self.leaf(self.pick('int', 'str'))}" for _ in range(rng.randint(0, 3))) + "}"
        if kind == "records":
            return "[" + ", ".join("{'name': %s, 'age': %s, 'city': %s}" % (self.leaf("str"), self.leaf("int"), self.quoted("Oslo")) for _ in range(rng.randint(0, 3))) + "]"
        inner = {"ints": "int", "strs": "str"}.get(kind)
        elements = [self.leaf(inner or self.pick("int", "str", "bool", "float")) for _ in range(rng.randint(0, 4))]
        if kind == "mixed" and self.chance(0.4):
            return "(" + ", ".join(elements) + ("," if len(elements) == 1 else "") + ")"
        return "[" + ", ".join(elements) + "]"

    def either(self, kind, depth):
        """What gives a value of each kind."""
        choice = self.rng.randrange(7)
        if choice == 0:
            return f"({self.expression(kind, depth)} if {self.expression('bool', depth)} else {self.expression(kind, depth)})"
        if choice == 1:
            return f"({self.expression(kind, depth)} {self.pick('or', 'and')} {self.expression(kind, depth)})"
        if choice == 2:
            return f"{self.expression(kind, depth)}|{self.pick('default', 'd')}({self.expression(kind, 0)}{self.pick('', '', ', true', ', boolean=true')})"
        if choice == 3 and kind in ("int", "str"):
            return f"{self.sequence(kind, depth)}|{self.pick('first', 'last', 'max', 'min')}"
        if choice == 4 and kind in ("int", "str"):
            return f"{self.base({'int': 'ints', 'str': 'strs'}[kind], depth)}[{self.pick('0', '-1', '1', self.expression('int', 0))}]"
        if choice == 5 and kind != "any":
            return f"({self.expression(kind, depth)})"
        return self.leaf(kind)

    def sequence(self, kind, depth):
        return self.expression({"int": "ints", "str": "strs"}[kind], depth)

    def of_int(self, depth):
        e = lambda kind: self.expression(kind, depth)
        rng = self.rng
        return rng.choice([
            lambda: f"({e('int')} {self.pick('+', '-', '*')} {e('int')})",
            lambda: f"({e('int')} {self.pick('//', '%')} {self.pick(e('int'), '3', '-4', '7')})",
            lambda: f"{self.pick('2', '3', '-2', '(-3)')} ** {rng.randint(0, 9)}",
            lambda: f"{self.pick('-', '+')}{e('int')}",
            lambda: f"{e(self.pick('str', 'ints', 'strs', 'dict', 'mixed'))}|{self.pick('length', 'count')}",
            lambda: f"{e('str')}|wordcount",
            lambda: f"{e('ints')}|sum{self.pick('', '(start=%s)' % self.expression('int', 0))}",
            lambda: f"{e('records')}|sum(attribute='age')",
            lambda: f"{e(self.pick('str', 'float', 'any'))}|int{self.pick('', '(7)', '(default=1)', '(0, 16)', '(base=8)')}",
            lambda: f"{e('int')}|abs",
            lambda: f"{self.base('str', depth)}.{self.pick('count', 'find', 'rfind')}({self.pick(self.quoted('a'), self.quoted(' '), e('str'))})",
            lambda: f"{self.base('mixed', depth)}.{self.pick('count', 'index')}({self.expression('int', 0)})",
            lambda: f"range(1, 9, 2).{self.pick('count', 'index')}({self.expression('int', 0)})",
            lambda: self.either("int", depth),
            lambda: self.either("int", depth),
            lambda: self.leaf("int"),
        ])()

    def of_float(self, depth):
        e = lambda kind: self.expression(kind, depth)
        return self.rng.choice([
            lambda: f"({e(self.pick('int', 'float'))} / {self.pick(e('int'), '4', '3', '8.0')})",
            lambda: f"({e('float')} {self.pick('+', '-', '*', '//', '%')} {e(self.pick('int', 'float'))})",
            lambda: f"{e(self.pick('float', 'float', 'int'))}|round{self.pick('', '(1)', '(2)', '(0)', '(-1)', '(1, %s)' % self.quoted('floor'), '(precision=2, method=%s)' % self.quoted('ceil'))}",
            lambda: f"{e(self.pick('str', 'int', 'any'))}|float{self.pick('', '(1.5)', '(default=0)')}",
            lambda: f"{e('float')}|abs",
            lambda: f"{e('float')} ** {self.pick('2', '0.5', '-1')}",
            lambda: self.either("float", depth),
            lambda: self.leaf("float"),
        ])()

    def of_bool(self, depth):
        e = lambda kind: self.expression(kind, depth)
        same = self.pick("int", "float", "str")
        return self.rng.choice([
            lambda: f"({e(same)} {self.pick('<', '<=', '>', '>=')} {e(same)})",
            lambda: f"({e(self.pick('int', 'str', 'any'))} {self.pick('==', '!=')} {e(self.pick('int', 'str', 'any'))})",
            lambda: f"({self.expression('int', 0)} < {e('int')} {self.pick('<=', '<', '!=')} {self.expression('int', 0)})",
            lambda: f"({e(self.pick('int', 'str'))} {self.pick('in', 'not in')} {e(self.pick('mixed', 'strs', 'ints', 'dict'))})",
            lambda: f"({e('str')} {self.pick('in', 'not in')} {e('str')})",
            lambda: f"not {e(self.pick('bool', 'any', 'int'))}",
            lambda: f"({e('bool')} {self.pick('and', 'or')} {e('bool')})",
            lambda: f"({e(self.pick('any', 'any', 'int', 'str', 'float', 'dict', 'mixed'))} is {self.pick('', '', 'not ')}{self.test(depth)})",
            lambda: f"({e('int')} is {self.pick('', 'not ')}{self.pick('odd', 'even', 'divisibleby 3', 'divisibleby(%s)' % self.expression('int', 0))})",
            lambda: f"{self.base('str', depth)}.{self.pick('startswith', 'endswith')}({self.pick(self.quoted('a'), self.expression('str', 0), '(%s, %s)' % (self.quoted('a'), self.quoted('b')))})",
            lambda: f"{self.base('str', depth)}.{self.pick('isdigit', 'isalpha', 'isupper', 'islower', 'isspace', 'istitle', 'isalnum', 'isnumeric', 'isdecimal', 'isidentifier', 'isprintable', 'isascii')}()",
            lambda: f"{self.base('dict', depth)}.{self.pick('keys', 'items')}().isdisjoint({e(self.pick('strs', 'dict', 'mixed'))})",
            lambda: self.leaf("bool"),
        ])()

    def test(self, depth):
        return self.rng.choice([
            lambda: self.rng.choice(TESTS),
            lambda: self.rng.choice(TESTS),
            lambda: f"{self.rng.choice([each for each in COMPARING if each.isalpha()])}({self.expression('any', 0)})",
            lambda: f"{self.rng.choice([each for each in ORDERING if each.isalpha()])}({self.expression('int', 0)})",
            lambda: f"in({self.expression('mixed', 0)})",
        ])()

    def of_str(self, depth):
        e = lambda kind: self.expression(kind, depth)
        few = lambda kind: self.expression(kind, 0)
        rng = self.rng
        return rng.choice([
            lambda: f"({e(self.pick('str', 'any', 'int'))} ~ {e(self.pick('str', 'float', 'mixed'))})",
            lambda: f"({e('str')} + {e('str')})",
            lambda: f"({e('str')} * {rng.randint(0, 4)})",
            lambda: f"{self.base('str', depth)}[{self.slice()}]",
            lambda: f"{e('str')}|{self.pick('upper', 'lower', 'capitalize', 'title', 'trim', 'escape', 'e', 'safe', 'forceescape', 'striptags', 'urlencode', 'string', 'reverse')}",
            lambda: f"{e(self.pick('str', 'any', 'float', 'mixed'))}|{self.pick('string', 'escape', 'forceescape', 'pprint', 'striptags', 'upper', 'title')}",
            lambda: f"{e(self.pick('any', 'dict', 'mixed', 'records', 'float', 'str'))}|tojson{self.pick('', '', '(indent=2)', '(1)')}",
            lambda: f"{e('str')}|truncate({rng.randint(0, 30)}{self.pick('', ', true', ', false', ', killwords=true', ', true, %s' % self.quoted('..'), ', leeway=0', ', false, %s, 2' % self.quoted('+'))})",
            lambda: f"{e('str')}|wordwrap({rng.randint(1, 20)}{self.pick('', ', false', ', true, %s' % self.quoted('|'), ', break_on_hyphens=false')})",
            lambda: f"{e('str')}|center{self.pick('', '(%d)' % rng.randint(0, 40), '(width=20)')}",
            lambda: f"{e('str')}|indent{self.pick('', '(2)', '(2, true)', '(%s)' % self.quoted('> '), '(first=true, blank=true)')}",
            lambda: f"{e('str')}|replace({self.pick(self.quoted('a'), self.quoted(' '), few('str'))}, {few('str')}{self.pick('', ', 1', ', count=2')})",
            lambda: f"{e(self.pick('strs', 'ints', 'mixed'))}|join{self.pick('', '(%s)' % self.quoted(', '), '(%s)' % few('str'), '(d=%s)' % self.quoted('-'))}",
            lambda: f"{e('records')}|join({self.quoted(', ')}, attribute={self.pick(self.quoted('name'), self.quoted('age'), self.quoted('tags.0'))})",
            lambda: f"{e(self.pick('dict', 'str', 'nested' if False else 'mixed'))}|urlencode",
            lambda: f"{e('str')}|urlize{self.pick('', '(20)', '(10, true)', '(target=%s)' % self.quoted('_blank'), '(rel=%s)' % self.quoted('me'), '(extra_schemes=[%s])' % self.quoted('tel:'))}",
            lambda: f"{e(self.pick('int', 'float'))}|filesizeformat{self.pick('', '(true)', '(binary=true)')}",
            lambda: f"{e('dict')}|xmlattr{self.pick('', '(false)', '(autospace=true)')}",
            lambda: f"{self.quoted(self.pick('%s', '%s-%s', '%05d|%s', '%.2f %s', '%x %r', '%-5s|%5s|', '%%%s', '%+d %e'))}|format({few(self.pick('int', 'str', 'float'))}{self.pick('', ', ' + few('int'), ', ' + few('str'))})",
            lambda: f"({self.quoted(self.pick('%s', '%d', '%5.1f', '%r', '%o', '%g', '%i%%'))} % {self.pick(few('int'), few('float'), few('str'), '(%s,)' % few('any'))})",
            lambda: f"{self.quoted(self.pick('{}', '{0}-{0}', '{:>8}|', '{:<6}|', '{:^9}|', '{!r}', '{:*^12}'))}.format({few(self.pick('int', 'str'))})",
            lambda: f"{self.quoted(self.pick('{:,}', '{:05}', '{:+.2f}', '{:.3e}', '{:x}', '{:#b}', '{:%}', '{:g}', '{:_}'))}.format({few(self.pick('int', 'float'))})",
            lambda: f"{self.quoted(self.pick('{a}{b}', '{b!r:>10}', '{a[0]}'))}.format(a={few('strs')}, b={few('any')})",
            lambda: f"{self.base('str', depth)}.{self.pick('upper', 'lower', 'strip', 'lstrip', 'rstrip', 'title', 'capitalize', 'swapcase', 'casefold', 'expandtabs')}()",
            lambda: f"{self.base('str', depth)}.{self.pick('strip', 'lstrip', 'rstrip')}({self.pick(self.quoted('a'), self.quoted(' x'), few('str'))})",
            lambda: f"{self.base('str', depth)}.replace({self.quoted(self.pick('a', 'o', ' '))}, {few('str')}{self.pick('', ', 1')})",
            lambda: f"{self.base('str', depth)}.{self.pick('zfill', 'center', 'ljust', 'rjust')}({rng.randint(0, 20)})",
            lambda: f"{self.base('str', depth)}.{self.pick('removeprefix', 'removesuffix')}({self.quoted(self.pick('a', 'T', '.'))})",
            lambda: f"{self.base('str', 0)}.join({e('strs')})",
            lambda: f"{self.base('str', depth)}.translate({self.pick('{97: 98, 32: none}', '{101: %s}' % few('str'), '%s.maketrans(%s, %s, %s)' % tuple(map(self.quoted, ('', 'ae', 'ea', ' '))))})",
            lambda: self.either("str", depth),
            lambda: self.either("str", depth),
            lambda: self.leaf("str"),
            lambda: self.leaf("str"),
        ])()

    def slice(self):
        part = lambda: self.pick("", "", "0", "1", "2", "-1", "-3", "5")
        return f"{part()}:{part()}{self.pick('', '', ':', ':2', ':-1', ':-2')}"

    def of_ints(self, depth):
        e = lambda kind: self.expression(kind, depth)
        rng = self.rng
        return rng.choice([
            lambda: f"range({rng.randint(0, 8)})|list",
            lambda: f"range({rng.randint(-3, 5)}, {rng.randint(0, 12)}{self.pick('', ', 2', ', 3')})|list",
            lambda: f"{e('strs')}|map({self.quoted(self.pick('length', 'int', 'wordcount'))})|list",
            lambda: f"{e('records')}|map(attribute={self.quoted('age')}{self.pick('', ', default=0')})|list",
            lambda: f"{e('ints')}|{self.pick('select', 'reject')}({self.quoted(self.pick('odd', 'even'))})|list",
            lambda: f"{e('ints')}|{self.pick('select', 'reject')}({self.quoted(self.pick(*ORDERING, 'divisibleby', 'in' if False else 'eq'))}, {self.expression('int', 0)})|list",
            lambda: self.same("ints", depth),
            lambda: self.leaf("ints"),
        ])()

    def of_strs(self, depth):
        e = lambda kind: self.expression(kind, depth)
        return self.rng.choice([
            lambda: f"{e('strs')}|map({self.quoted(self.pick('upper', 'lower', 'trim', 'title', 'capitalize', 'escape', 'string'))})|list",
            lambda: f"{e('strs')}|map({self.quoted('replace')}, {self.quoted('a')}, {self.expression('str', 0)})|list",
            lambda: f"{e('records')}|map(attribute={self.quoted(self.pick('name', 'city'))})|list",
            lambda: f"{self.base('str', depth)}.{self.pick('split', 'rsplit')}({self.pick('', self.quoted(' '), self.quoted('a'), '%s, 1' % self.quoted(' '))})",
            lambda: f"{self.base('str', depth)}.splitlines({self.pick('', 'true')})",
            lambda: f"{self.base('str', depth)}.{self.pick('partition', 'rpartition')}({self.quoted(self.pick(' ', 'a'))})",
            lambda: f"{e('str')}|list",
            lambda: f"{e('dict')}|list",
            lambda: f"{self.base('dict', depth)}.keys()|list",
            lambda: f"{e('strs')}|{self.pick('select', 'reject')}{self.pick('', '(%s)' % self.quoted(self.pick('lower', 'upper', 'string')), '(%s, %s)' % (self.quoted('in'), self.expression('strs', 0)))}|list",
            lambda: self.same("strs", depth),
            lambda: self.leaf("strs"),
        ])()

    def of_mixed(self, depth):
        e = lambda kind: self.expression(kind, depth)
        rng = self.rng
        several = self.pick(*LISTS)
        return rng.choice([
            lambda: f"{e(several)}|batch({rng.randint(1, 4)}{self.pick('', ', %s' % self.expression('str', 0), ', fill_with=0')})|list",
            lambda: f"{e(several)}|slice({rng.randint(1, 4)}{self.pick('', ', %s' % self.expression('str', 0))})|map({self.quoted('list')})|list",
            lambda: f"{e('dict')}|dictsort{self.pick('', '(true)', '(false, %s)' % self.quoted('value'), '(reverse=true)', '(by=%s)' % self.quoted('key'))}",
            lambda: f"{e('dict')}|items|list",
            lambda: f"{self.base('dict', depth)}.{self.pick('items', 'values')}()|list",
            lambda: f"{e('records')}|groupby({self.quoted(self.pick('city', 'age'))}{self.pick('', ', default=%s' % self.quoted('?'), ', case_sensitive=true')})|{self.pick('list', 'map(%s)|list' % self.quoted('first'), 'map(attribute=%s)|list' % self.quoted('grouper'))}",
            lambda: f"[{e('any')}, {e('any')}]",
            lambda: f"({e('any')}, {e('any')})",
            lambda: self.same("mixed", depth),
            lambda: self.leaf("mixed"),
        ])()

    def of_records(self, depth):
        e = lambda kind: self.expression(kind, depth)
        return self.rng.choice([
            lambda: f"{e('records')}|sort(attribute={self.quoted(self.pick('age', 'name', 'city', 'city,age', 'age,name'))}{self.pick('', ', reverse=true', ', case_sensitive=true')})",
            lambda: f"{e('records')}|{self.pick('selectattr', 'rejectattr')}({self.quoted('age')}, {self.quoted(self.pick('gt', 'eq', 'lt', '>=', '=='))}, {self.expression('int', 0)})|list",
            lambda: f"{e('records')}|{self.pick('selectattr', 'rejectattr')}({self.quoted(self.pick('name', 'age', 'tags', 'missing'))}{self.pick('', ', %s' % self.quoted('defined'))})|list",
            lambda: f"{e('records')}|unique(attribute={self.quoted('city')}{self.pick('', ', case_sensitive=true')})|list",
            lambda: f"{self.base('records', depth)}[{self.slice()}]",
            lambda: self.leaf("records"),
        ])()

    def same(self, kind, depth):
        """Lists that keep the kind of their elements."""
        e = lambda: self.expression(kind, depth)
        return self.rng.choice([
            lambda: f"({e()} + {e()})",
            lambda: f"({e()} * {self.rng.randint(0, 3)})",
            lambda: f"{self.base(kind, depth)}[{self.slice()}]",
            lambda: f"{e()}|sort{self.pick('', '(true)', '(reverse=true)', '(case_sensitive=true)')}",
            lambda: f"{e()}|unique{self.pick('', '(true)')}|list",
            lambda: f"{e()}|reverse|list",
            lambda: f"{e()}|list",
            lambda: self.either(kind, depth),
        ])()

    def of_dict(self, depth):
        e = lambda kind: self.expression(kind, depth)
        return self.rng.choice([
            lambda: f"dict({self.rng.choice(NAMES)}={e('any')})",
            lambda: f"dict({e('dict')}, {self.rng.choice(NAMES)}={e('int')})",
            lambda: "{%s: %s}" % (self.quoted(self.rng.choice(NAMES)), e("any")),
            lambda: "{%s: %s, %s: %s}" % (e("int"), e("str"), self.quoted("a"), e("mixed")),
            lambda: f"{self.sequence_of_records(depth)}|{self.pick('first', 'last')}",
            lambda: self.either("dict", depth),
            lambda: self.leaf("dict"),
            lambda: self.leaf("dict"),
        ])()

    def sequence_of_records(self, depth):
        return self.expression("records", depth)

    def of_any(self, depth):
        if self.macros and self.chance(0.15):
            return self.macro_call(depth)
        if self.loops and self.chance(0.3):
            return self.loop_value()
        choice = self.rng.randrange(12)
        if choice == 0:
            return f"{self.base('dict', depth)}.{self.pick('get(%s)' % self.quoted(self.rng.choice(NAMES)), 'get(%s, %s)' % (self.quoted('x'), self.expression('any', 0)), 'name', 'missing', 'age')}"
        if choice == 1:
            return f"{self.base('dict', depth)}[{self.quoted(self.rng.choice(NAMES))}]"
        if choice == 2:
            return f"{self.expression('mixed', depth)}|{self.pick('first', 'last', 'length', 'max', 'min')}"
        if choice == 3:
            return f"{self.expression('any', depth)}|{self.rng.choice(PLAIN_FILTERS)}"
        if choice == 4:
            return f"{self.expression(self.pick('dict', 'str'), depth)}|attr({self.quoted(self.pick('name', 'missing', 'age'))})"
        if choice == 5:
            return f"{self.base(self.pick('mixed', 'strs', 'str'), depth)}[{self.expression('int', depth)}]"
        return self.expression(self.rng.choice([each for each in KINDS if each != "any"]), depth)

    def loop_value(self):
        return "loop." + self.pick("index", "index0", "revindex", "revindex0", "first", "last", "length", "previtem", "nextitem", "depth", "depth0", "cycle(%s, %s)" % (self.expression("any", 0), self.expression("any", 0)), "changed(%s)" % self.expression("any", 0))

    def macro_call(self, depth):
        name, count = self.rng.choice(self.macros)
        given = self.rng.randint(0, count + (1 if self.chance(0.1) else 0))
        arguments = [self.expression("any", depth) for _ in range(given)]
        if count and self.chance(0.2):
            arguments.append(f"p{count - 1}={self.expression('any', 0)}")
        return f"{name}({', '.join(arguments)})"

    # Statements

    def tag(self, text):
        left, right = self.syntax["block"]
        return f"{left}{self.mark()} {text} {self.mark()}{right}".replace(" +" + right, " " + self.pick("+", "") + right)

    def mark(self):
        return self.pick("", "", "", "", "", "-", "+") if self.chance(0.5) else ""

    def output(self, expression):
        left, right = self.syntax["variable"]
        return f"{left}{self.pick('', '', '-')} {expression} {self.pick('', '', '-')}{right}"

    def text(self):
        return self.pick(" ", "\n", "\n", "\n  ", " - ", "text", "<p>", "</p>\n", "a & b", "é ", "\n\n", "  \t", ", ", ": ")

    def captured(self, depth):
        """The body of something that does not write its text at once."""
        self.captures += 1
        try:
            return self.body(depth=depth)
        finally:
            self.captures -= 1

    def body(self, size=None, depth=2):
        self.scope.append([])
        try:
            return "".join(self.statement(depth) for _ in range(size or self.rng.randint(1, 3)))
        finally:
            self.scope.pop()

    def statement(self, depth):
        if depth <= 0 or self.chance(0.45):
            return self.text() + self.output(self.expression("any", 3))
        return self.text() + self.rng.choice([
            self.if_, self.if_, self.for_, self.for_, self.for_, self.set_, self.set_, self.set_block, self.with_, self.macro, self.call, self.filter,
            self.comment, self.raw, self.autoescape, self.namespace, self.do, self.change, self.recursive, self.cycler, self.joiner, self.include,
        ])(depth - 1) + self.text()

    def new_name(self):
        self.names += 1
        return self.pick("v", "w", "item", "value") + str(self.names % 4)

    def if_(self, depth):
        text = self.tag(f"if {self.expression(self.pick('bool', 'any'))}") + self.body(depth=depth)
        if self.chance(0.3):
            text += self.tag(f"elif {self.expression('bool')}") + self.body(depth=depth)
        if self.chance(0.5):
            text += self.tag("else") + self.body(depth=depth)
        return text + self.tag("endif")

    def for_(self, depth):
        name, other = self.new_name(), self.new_name()
        kind = self.pick(*LISTS, "items")
        inner = {"ints": "int", "strs": "str", "mixed": "any", "records": "dict"}.get(kind)
        if kind == "items":
            header, names = f"{name}, {other} in {self.base('dict', 2)}.items()", [(name, "str"), (other, "any")]
        else:
            header, names = f"{name} in {self.expression(kind, 2)}", [(name, inner)]
        self.scope.append(names)
        if self.chance(0.2):
            header += f" if {self.expression('bool', 1)}"
        self.loops += 1
        body = self.body(depth=depth)
        if self.chance(0.12):
            body += self.tag(f"if {self.expression('bool', 1)}") + self.tag(self.pick("break", "continue")) + self.tag("endif") + self.body(1, depth)
        self.loops -= 1
        self.scope.pop()
        if self.chance(0.25):
            body += self.tag("else") + self.body(1, depth)
        return self.tag("for " + header) + body + self.tag("endfor")

    def recursive(self, depth):
        left = self.tag(f"for each in {self.pick('nested', 'mixed', '[[1, [2, 3]], [4]]')} recursive")
        return left + self.output("loop.depth") + self.output("loop(each) if each is iterable and each is not string else each") + self.tag("endfor")

    def set_(self, depth):
        if self.chance(0.2):
            one, other = self.new_name(), self.new_name()
            text = self.tag(f"set {one}, {other} = {self.expression('any')}, {self.expression('any')}")
            self.scope[-1] += [(one, "any"), (other, "any")]
            return text
        name, kind = self.new_name(), self.rng.choice(KINDS)
        text = self.tag(f"set {name} = {self.expression(kind)}")
        self.scope[-1].append((name, kind))
        return text

    def set_block(self, depth):
        name = self.new_name()
        text = self.tag(f"set {name}{self.pick('', '', ' | upper', ' | trim | title', ' | length')}") + self.captured(depth) + self.tag("endset")
        self.scope[-1].append((name, "str"))
        return text

    def with_(self, depth):
        name = self.new_name()
        text = f"with {name} = {self.expression('int')}"
        self.scope.append([(name, "int")])
        text = self.tag(text) + self.body(depth=depth) + self.tag("endwith")
        self.scope.pop()
        return text

    def macro(self, depth):
        name, count = f"macro{len(self.macros)}", self.rng.randint(0, 3)
        parameters = [f"p{each}" for each in range(count)]
        self.scope.append([(each, "any") for each in parameters])
        shown = [each + (f"={self.expression('any', 0)}" if place >= count - 1 and self.chance(0.6) else "") for place, each in enumerate(parameters)]
        loops, self.loops = self.loops, 0
        body = self.captured(depth)
        if self.chance(0.3):
            body += self.output(self.pick("varargs", "kwargs", "caller is defined", "caller()", "caller() if caller else ''"))
        self.loops = loops
        self.scope.pop()
        self.macros.append((name, count))
        text = self.tag(f"macro {name}({', '.join(shown)})") + body + self.tag("endmacro")
        return text + self.output(self.macro_call(1))

    def call(self, depth):
        if not self.macros:
            return self.macro(depth)
        parameters = self.pick("", "", "(x)")
        self.scope.append([("x", "any")] if parameters else [])
        text = self.tag(f"call{parameters} {self.macro_call(1)}") + self.captured(depth) + self.tag("endcall")
        self.scope.pop()
        return text

    def filter(self, depth):
        return self.tag("filter " + self.pick("upper", "lower", "title", "trim", "escape", "replace('a', 'b')", "indent(2)", "upper|trim", "wordcount", "center(30)", "truncate(12)")) + self.captured(depth) + self.tag("endfilter")

    def comment(self, depth):
        left, right = self.syntax["comment"]
        return f"{left}{self.pick('', '-')} not {self.text()} shown {self.pick('', '-')}{right}"

    def raw(self, depth):
        return self.tag("raw") + self.text() + self.output("not.read") + self.tag("endraw")

    def autoescape(self, depth):
        return self.tag(f"autoescape {self.pick('true', 'false', self.expression('bool', 1))}") + self.body(depth=depth) + self.tag("endautoescape")

    def namespace(self, depth):
        text = self.tag(f"set ns = namespace(count={self.expression('int', 1)}, last={self.expression('any', 1)})")
        text += self.tag(f"for each in {self.expression('ints', 1)}") + self.tag("set ns.count = ns.count + each") + self.tag("endfor")
        return text + self.output("ns.count") + self.output("ns.last")

    def do(self, depth):
        return self.tag("set grown = []") + self.tag(f"do grown.{self.pick('append', 'extend')}({self.expression('strs', 1)})") + self.tag(f"do grown.insert(0, {self.expression('any', 1)})") + self.output("grown") + self.output(self.pick("grown.pop()", "grown|length", "grown.reverse()", "grown.sort()"))

    def change(self, depth):
        key = lambda: self.expression(self.pick("str", "int", "any"), 0)
        change = lambda: self.output(self.rng.choice([
            lambda: f"changed.setdefault({key()}{self.pick('', ', ' + self.expression('any', 0))})",
            lambda: f"changed.pop({key()}{self.pick('', ', ' + self.expression('any', 0))})",
            lambda: "changed.popitem()",
            lambda: f"changed.update({self.expression('dict', 0)}{self.pick('', ', a=1')})",
            lambda: "changed.clear()",
        ])())
        return self.tag(f"set changed = dict({self.expression('dict', 1)})") + change() + self.pick("", change()) + self.output("changed")

    def cycler(self, depth):
        return self.tag("set c = cycler('odd', 'even')") + self.output("c.next()") + self.output("c.current") + self.output("c.next()") + self.tag("do c.reset()") + self.output("c.next()")

    def joiner(self, depth):
        return self.tag("set j = joiner(' | ')") + self.tag("for each in range(3)") + self.output("j()") + self.output("each") + self.tag("endfor")

    def include(self, depth):
        # Jinja writes an include without context at once, even inside of what keeps its text for later.
        without = "" if self.captures else " without context"
        return self.rng.choice([
            lambda: self.tag(f"include 'part.html'{self.pick('', without, ' with context', ' ignore missing')}"),
            lambda: self.tag(f"include {self.pick(self.quoted('nowhere'), '[%s, %s]' % (self.quoted('nowhere'), self.quoted('part.html')))}{self.pick('', ' ignore missing')}"),
            lambda: self.tag(f"import 'tools.html' as tools{self.pick('', ' with context')}") + self.output(f"tools.shout({self.expression('any', 1)})") + self.output("tools.version"),
            lambda: self.tag(f"from 'tools.html' import shout{self.pick('', ' as loud', ', version')}{self.pick('', ' with context')}") + self.output(self.pick("shout", "shout", "loud") + f"({self.expression('str', 1)})"),
        ])()

    def template(self):
        text = self.body(self.rng.randint(1, 5))
        if self.chance(0.12):
            text = self.tag("extends 'base.html'") + text + self.block("title") + self.block("content")
        return text

    def block(self, name):
        body = self.body(2, 1)
        if self.chance(0.4):
            body += self.output(self.pick("super()", "super()|upper", "self.title()"))
        return self.tag(f"block {name}{self.pick('', '', ' scoped')}") + body + self.tag(f"endblock {self.pick('', name)}")


SYNTAXES = [
    {"block": ("{%", "%}"), "variable": ("{{", "}}"), "comment": ("{#", "#}")},
    {"block": ("<%", "%>"), "variable": ("${", "}"), "comment": ("<!--", "-->")},
    {"block": ("[%", "%]"), "variable": ("[[", "]]"), "comment": ("[#", "#]")},
]


def broken(rng, text):
    """Answer the text with a small mistake."""
    if not text:
        return text
    at = rng.randrange(len(text))
    return rng.choice([
        lambda: text[:at] + text[at + 1:],
        lambda: text[:at] + rng.choice("{}%()[]|'\"~,.:-+=<>! \n") + text[at:],
        lambda: text[:at],
        lambda: text[:at] + text[at + rng.randint(1, 8):],
    ])()


def environment_for(rng, syntax, templates):
    options = {}
    if syntax is not SYNTAXES[0]:
        for name in "block", "variable", "comment":
            options[name + "_start_string"], options[name + "_end_string"] = syntax[name]
    for name in "trim_blocks", "lstrip_blocks", "keep_trailing_newline", "autoescape":
        options[name] = rng.random() < 0.35
    if rng.random() < 0.05:
        options["newline_sequence"] = "\r\n"
    undefined = rng.choices(["Undefined", "ChainableUndefined", "DebugUndefined", "StrictUndefined"], [70, 12, 9, 9])[0]
    kind = rng.choice([SandboxedEnvironment, SandboxedEnvironment, ImmutableSandboxedEnvironment])
    return kind(undefined=getattr(jinja2, undefined), extensions=["jinja2.ext.do", "jinja2.ext.loopcontrols"], loader=DictLoader(templates), **options)


def noting_addresses(function):
    """Answer a filter that also notes when it measures a text with an address."""
    @functools.wraps(function)
    def measuring(*arguments, **keywords):
        measured_addresses.extend(ADDRESS.findall(str(arguments)))
        return function(*arguments, **keywords)
    return measuring


for name in "count", "length", "truncate", "wordcount":
    jinja2.filters.FILTERS[name] = noting_addresses(jinja2.filters.FILTERS[name])


def case_for(seed, number):
    """Answer a case, or None when the text depends on the memory of Python."""
    rng = random.Random(f"{seed}-{number}")
    syntax = rng.choices(SYNTAXES, [90, 5, 5])[0]
    grammar = Grammar(rng, syntax)
    part = Grammar(rng, syntax)
    source = grammar.template()
    if rng.random() < 0.06:
        source = broken(rng, source)
    templates = {
        "part.html": part.text() + part.output(part.expression("any", 2)) + part.text(),
        "tools.html": part.tag("set version = 3") + part.tag("macro shout(what)") + part.output("what|upper") + "!" + part.output("s") + part.tag("endmacro"),
        "base.html": "<title>" + part.tag("block title") + part.output(part.expression("str", 2)) + part.tag("endblock") + "</title>\n" + part.tag("block content") + "nothing" + part.tag("endblock") + part.output(part.expression("any", 1)),
    }
    environment = environment_for(rng, syntax, templates)
    data = Data(rng).all()
    measured_addresses.clear()
    case = {"test": "random", "number": number, "kind": "render", "environment": cases.settings(environment, sorted(templates)), "templates": templates, "name": None, "source": source, "data": cases.encoded(data)}
    try:
        case["result"] = {"text": environment.from_string(source).render(data)}
        json.dumps(case["result"], ensure_ascii=False).encode("utf-8")
    except RecursionError:
        return None
    except UnicodeEncodeError:
        return None
    except Exception as error:
        case["result"] = cases.failure(error)
    outcome = str(case["result"])
    return None if measured_addresses or ADDRESS.search(outcome) or len(outcome) > 100_000 else case


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("count", type=int)
    parser.add_argument("file")
    parser.add_argument("--seed", default="jinja")
    options = parser.parse_args()
    sys.set_int_max_str_digits(4300)
    written = number = 0
    kinds = {}
    with open(options.file, "w", encoding="utf-8") as file:
        while written < options.count:
            number += 1
            case = case_for(options.seed, number)
            if case is None:
                continue
            file.write(json.dumps(case, ensure_ascii=False) + "\n")
            written += 1
            kind = case["result"].get("error", "text")
            kinds[kind] = kinds.get(kind, 0) + 1
    print(written, "random templates:", ", ".join(f"{count} {kind}" for kind, count in sorted(kinds.items(), key=lambda each: -each[1])))


if __name__ == "__main__":
    main()
