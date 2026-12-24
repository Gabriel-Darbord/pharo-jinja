# Speed

A template is prepared once, and rendered many times. Keep the `JinjaTemplate`, or let the
environment keep it with `templateNamed:`.

These numbers are milliseconds for one rendering, on one laptop with an Arm processor and
Pharo 14, beside Jinja 3.1.6 on Python 3.13 at the same moment. They only give an idea.

| Template | Pharo | Python in its sandbox | Python |
| --- | ---: | ---: | ---: |
| a table of 1,000 rows of 10 numbers | 4.4 | 5.4 | 4.1 |
| the same with texts to escape | 10.5 | 5.2 | 3.9 |
| 1,000 people, with a macro and filters | 7.7 | 7.3 | 5.9 |
| a loop that adds 10,000 numbers | 3.2 | 5.4 | 1.3 |

To prepare one of them takes 0.1 to 0.2 milliseconds here, and 0.4 to 1.2 in Python.

The filters that go through many values take several times longer than in Python, where
they are written in C: `sort`, `tojson`, `format`, `wordwrap`.

## Measure it yourself

`JinjaBenchmark`, in the group `Comparison` of the baseline, measures these templates:

```smalltalk
JinjaBenchmark new report.
```

```bash
python comparison/speed.py
```

## Why the templates are not compiled to methods

Jinja makes Python code of a template. This library walks a tree of nodes. The profiler
showed that a page spends its time on finding the values, printing and escaping them, and
writing the result. Methods would do the same work. They would only save the step from one
node to the next, which is a small part.

A tree also has advantages. Preparing a template is quick, nothing is added to the image,
and a template from the web never becomes code.

What makes the tree quick:

- **Names become numbers.** `JinjaBinder` finds out once which variable a name means. A
  rendering then reads an array, not a dictionary.
- **Constants are computed once**, such as `{{ 'a' | upper }}`.
- **The next texts are written together.** `JinjaOutput` counts the size, so that a limit costs
  almost nothing.
- **Escaping copies whole runs** of characters between those that change.
