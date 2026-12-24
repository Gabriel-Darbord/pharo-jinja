# Jinja for Pharo

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-jinja/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-jinja/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Render the templates of [Jinja](https://jinja.palletsprojects.com/) in Pharo.

Jinja is the template language of Python. Many tools use it for web pages,
configuration files, reports and generated code. Each language model on Hugging
Face also comes with a Jinja template, which turns a conversation into the exact
text that the model was trained on. With this library, a template that somebody
wrote for Python gives the same text in Pharo.

It follows Jinja 3.1.6. It is written in Pharo only, and needs no other library.

## Install

Load the project in Pharo 13, 14 or 15:

```smalltalk
Metacello new
	baseline: 'Jinja';
	repository: 'github://Gabriel-Darbord/pharo-jinja:main/src';
	load.
```

## Example

```smalltalk
template := JinjaTemplate fromString: 'Hello {{ name | title }}!{% for item in items %} {{ loop.index }}. {{ item }}{% endfor %}'.
template render: { 'name' -> 'ada'. 'items' -> #( 'tea' 'bread' ) }.
	"'Hello Ada! 1. tea 2. bread'"
```

A template is prepared once. Keep it, and render it as often as you like.

**The result is escaped for HTML**, because a template that is made from a string
can be for a web page: `<` becomes `&lt;`. For other texts, such as source code or
mails, switch this off:

```smalltalk
environment := JinjaEnvironment new autoescape: false; yourself.
(environment templateFromString: '{{ a }} < {{ b }}') render: { 'a' -> '<1>'. 'b' -> 2 }.
	"'<1> < 2'"
```

The template of a language model, from the folder with the files of the model:

```smalltalk
template := JinjaChatTemplate fromDirectory: '/path/to/Qwen3-0.6B' asFileReference.
template conversation
	system: 'You are a poet.';
	user: 'Write a line about the sea.';
	prompt.
```

## What it does

- The whole language: expressions, filters, tests, `if`, `for`, `set`, `with`,
  macros, inheritance, `include`, `import`, line statements, whitespace control and
  other delimiters. All filters, tests and functions that come with Jinja are there.
- The values of Python: `7 // 2`, `'%s' % x`, slices, `dict.items()`, and how a
  float, a list or `None` is printed.
- Safety by default. A template can send no message to your objects unless you
  allow it, and it has a limit on its time, its memory and its size.
- Errors that name the line of the template. The inspector and the debugger show
  the template with this line marked.
- Chat templates as `apply_chat_template` of Python's `transformers`, with tools,
  documents and the parts that a model is trained on.
- It is [compared with Python](docs/comparison.md) on the tests of Jinja, on random
  templates and on the chat templates of many models.

## What it does not do

- The asynchronous part of Jinja (`enable_async`, `await`) is left out.
- Python itself is not there. A template that uses complex numbers or bytes gets an
  error that names them.
- The bytecode cache, native types and the compiler to Python have no counterpart.
- It does not turn text into tokens, and does not run models. See the related
  projects.

[What differs from Python](docs/differences.md) has the complete list.

## Documentation

- [Templates](docs/templates.md): environments, loaders, your own filters and
  functions, extensions, errors.
- [Values](docs/values.md): which Pharo object is which value of Python.
- [Safety](docs/safety.md): what a template can do, its limits, and escaping.
- [Chat templates](docs/chat-templates.md): the text for a language model.
- [What differs from Python](docs/differences.md)
- [Inspector and debugger](docs/inspector.md)
- [Speed](docs/speed.md)
- [Comparison with Python](docs/comparison.md), and the
  [tests of Jinja that are left out](docs/jinja-tests.md)
- [Development](docs/development.md): the packages, the tests and the scripts.
- [Changelog](CHANGELOG.md)

For the language itself, read the
[documentation for template designers](https://jinja.palletsprojects.com/en/stable/templates/)
of Jinja.

## Is another template library better for you?

- [Mustache](https://github.com/noha/mustache) is right when a template should hold
  no logic. Its language is very small, and exists in many programming languages.
- [Pharo-Temple](https://github.com/astares/Pharo-Temple) and
  [PETPharoTemplateEngine](https://github.com/kasperosterbye/PETPharoTemplateEngine)
  run Pharo code inside of the template. They are good for your own templates, when
  nobody else has to read them. Do not use them for a template that you do not trust.

Take this library when the template exists already, when it is also used outside of
Pharo, or when you do not trust it.

## Related projects

- [pharo-tokenizers](https://github.com/Gabriel-Darbord/pharo-tokenizers) turns the
  text of a chat template into the numbers that a model reads.
- [pharo-onnxruntime](https://github.com/Gabriel-Darbord/pharo-onnxruntime) runs
  models.

## Licence

This project has the [MIT](LICENSE) licence. What comes from somewhere else:

- The behaviour follows [Jinja](https://github.com/pallets/jinja) and
  [MarkupSafe](https://github.com/pallets/markupsafe) (BSD-3-Clause), Python (PSF
  licence) and [transformers](https://github.com/huggingface/transformers)
  (Apache-2.0). The texts of the errors are theirs, and so are the words of `lipsum`.
- The tables of characters in `JinjaUnicode` are made with Python 3.13 from the Unicode
  Character Database, under the [Unicode licence](https://www.unicode.org/license.txt).
- The names in `JinjaEntities` are those of the HTML standard, as Python lists them.
- The tests of Jinja and the chat templates of models are not in this repository. The
  scripts of the comparison fetch them.
