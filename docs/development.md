# Development

## Packages

| Package | What it holds |
| --- | --- |
| `Jinja` | the language, without any dependency |
| `Jinja-ChatTemplates` | conversations with language models |
| `Jinja-Inspector` | the panes of the inspector |
| `Jinja-Tests` | the unit tests, and a test that runs the examples in the class comments |
| `Jinja-Comparison` | does again what Python did, and compares. Needs pharo-tokenizers |

The baseline has the groups `Core`, `Chat`, `Inspector`, `default` (these three), `Tests` and
`Comparison`. The tests and the comparison do not load by default.

## From a source to a text

1. `JinjaLexer` cuts the source into tokens, as `lexer.py` of Jinja does.
2. `JinjaParser` makes a tree of nodes, with one class for each statement and expression.
3. `JinjaBinder` finds for each name the variable that it means, and computes the constants.
   Jinja does this in `compiler.py` and `idtracking.py`. Many strange cases of the language
   come from there, so the names of the classes follow it: a `JinjaRoutine` is what is a
   Python function there, and a `JinjaScope` is its `Frame`.
4. `JinjaRun` is one rendering. It goes through the nodes with a `JinjaFrame`, writes to a
   `JinjaOutput`, and looks at the limits.

What Python does with a value is in the subclasses of `JinjaType`, one for each type of
Python. `nil jinjaType` is the type of `None`. A program can give any object, and most of them
get `JinjaForeignType`, which allows nothing.

Filters, tests and functions are methods with a pragma: `<jinjaFilter: 'center'
arguments: #( … )>`, `<jinjaTest:arguments:>`, `<jinjaGlobal:arguments:>`. The methods of
Python's types have `<jinjaMethod:arguments:>`. The pragmas are read once. After a
change of one, run:

```smalltalk
JinjaEnvironment reset.
```

A built-in operation must end soon by itself, because nothing can stop it from the outside.
Each thing that a template can repeat sends `tick` to the run, which looks at the time and the
memory. Do not make a value from a size that the template chose without `checkSize:` before.

## Tests

```smalltalk
Metacello new
	baseline: 'Jinja';
	repository: 'tonel:///path/to/pharo-jinja/src';
	load: 'Tests'.
```

Then run the package `Jinja-Tests`. It needs no file and no network.

[Comparison with Python](comparison.md) says how to run the comparison. Run it after each
change of the language, also with a new seed.

## Continuous integration

`ci.yml` runs the tests and the comparison on the Pharo versions that are released.
`optional.yml` runs both on the development version of Pharo, which can break for reasons
outside of this repository, so a failure there does not stop a merge.

`references.yml` makes the files of the comparison, and keeps them until something in
`comparison/` changes.

## Data from elsewhere

- `JinjaUnicode` has the letters, digits, spaces and cases of the characters, taken from
  Python 3.13, so that they do not depend on the version of Pharo.
- `JinjaEntities` has the names of HTML entities, for the filter `striptags`.
- [jinja-tests.md](jinja-tests.md) is made by a script:

  ```bash
  python3 comparison/left_out.py /tmp/jinja-comparison/jinja-tests.json > docs/jinja-tests.md
  ```
