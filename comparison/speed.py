"""Measure Jinja with the templates of JinjaBenchmark, for docs/speed.md.

    python comparison/speed.py

For each template: the milliseconds to prepare it, and to render it once.
"""
import statistics
import time

import jinja2
from jinja2.sandbox import SandboxedEnvironment

TABLE = """<table>
{% for row in rows %}  <tr class="{{ loop.cycle('odd', 'even') }}">
{% for cell in row %}    <td>{{ cell }}</td>
{% endfor %}  </tr>
{% endfor %}</table>"""
PEOPLE = """{% macro field(name, value) %}<dt>{{ name }}</dt><dd>{{ value|default('-') }}</dd>{% endmacro -%}
{% for person in people if person.age > 20 %}<dl id="p{{ loop.index }}">
{{- field('Name', person.name|title) }}{{ field('Age', person.age + 1) }}{{ field('Tags', person.tags|join(', ')) -}}
</dl>{% if not loop.last %}<hr>{% endif %}
{% endfor %}"""
SUM = "{% set ns = namespace(total=0) %}{% for i in range(10000) %}{% if i % 3 == 0 %}{% set ns.total = ns.total + i * 2 %}{% endif %}{% endfor %}{{ ns.total }}"

ROWS = [[row * 10 + column for column in range(10)] for row in range(1000)]
WORDS = [["<%d & %d>" % (row, column) for column in range(10)] for row in range(1000)]
PEOPLE_DATA = [{"name": "ada %d" % i, "age": i % 60, "tags": ["a", "b", "c%d" % i]} for i in range(1000)]
CASES = [
    ("a table of 1,000 rows of 10 numbers", TABLE, {"rows": ROWS}),
    ("the same with texts to escape", TABLE, {"rows": WORDS}),
    ("1,000 people, with a macro and filters", PEOPLE, {"people": PEOPLE_DATA}),
    ("a loop that adds numbers", SUM, {}),
]


def milliseconds(block, times):
    found = []
    for _ in range(times):
        start = time.perf_counter()
        block()
        found.append((time.perf_counter() - start) * 1000)
    return statistics.median(found)


def main():
    print("Jinja", jinja2.__version__)
    for name, source, data in CASES:
        results = []
        for kind in jinja2.Environment, SandboxedEnvironment:
            environment = kind(autoescape=True, cache_size=0)
            results.append(milliseconds(lambda: environment.from_string(source), 50))
            template = environment.from_string(source)
            results.append(milliseconds(lambda: template.render(data), 20))
        print("%s: prepare %.2f, render %.2f, in the sandbox %.2f" % (name, results[0], results[1], results[3]))


if __name__ == "__main__":
    main()
