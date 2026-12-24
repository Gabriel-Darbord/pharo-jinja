# Templates

## A template

```smalltalk
template := JinjaTemplate fromString: 'Hello {{ name }}!'.
template render: { 'name' -> 'Ada' }. "'Hello Ada!'"
template render.                      "'Hello !'"
```

`render:` takes a dictionary, or an array of associations. The names are strings or
symbols. [Values](values.md) says what the template sees.

A template holds nothing of a rendering, so several processes can render it at the
same time.

## An environment

An environment has what several templates share: how the tags look, where templates
are loaded from, the filters and the limits. Set it up first, and make the templates
after that.

```smalltalk
environment := JinjaEnvironment new.
environment autoescape: false.
environment filterAt: 'shout' put: [ :text | text asUppercase , '!' ].
environment testAt: 'long' put: [ :text | text size > 10 ].
environment globalAt: 'site' put: 'Pharo'.
environment globalAt: 'add' put: (JinjaFunction on: [ :a :b | a + b ]).
(environment templateFromString: '{{ site | shout }} {{ add(1, 2) }} {{ site is long }}') render.
	"'PHARO! 3 False'"
```

- A filter or a test is a block. Its first argument is the value on the left.
- A function that a template can call is a `JinjaFunction`. A plain block in the data
  can not be called, so no block gets into a template by accident.
- `JinjaFunction withKeywords: [ :a :named | … ]` gets the named arguments of the call
  in a dictionary, after the others. `JinjaFunction withContext: [ :context :a | … ]`
  gets the `JinjaContext`, which knows the variables, before them. Both can also be used
  for a filter or a test.
- `finalizeBlock:` is a block that changes each value before it is written.
- `undefinedClass:` says what happens with a name that has no value:
  `JinjaUndefined` writes nothing, `JinjaStrictUndefined` is an error,
  `JinjaChainableUndefined` allows `a.b.c` when `a` is missing, and
  `JinjaDebugUndefined` writes the name.

## Several templates

`extends`, `include` and `import` ask the loader of the environment:

```smalltalk
environment := JinjaEnvironment new.
environment loader: (JinjaDictionaryLoader on: {
	'page.html' -> '<h1>{% block title %}{% endblock %}</h1>'.
	'tea.html' -> '{% extends "page.html" %}{% block title %}{{ name }}{% endblock %}' } asDictionary).
(environment templateNamed: 'tea.html') render: { 'name' -> 'Tea & bread' }.
	"'<h1>Tea &amp; bread</h1>'"
```

| Loader | Where a template comes from |
| --- | --- |
| `JinjaFileLoader on: directory` | a file. A name can not lead out of the directory |
| `JinjaFileLoader onAll: directories` | the first directory that has the file |
| `JinjaDictionaryLoader on: dictionary` | a dictionary from names to sources |
| `JinjaBlockLoader on: [ :name \| … ]` | what the block answers, or nil when there is none |
| `JinjaPrefixLoader on: dictionary` | another loader for each first part of a name, as in `mail/hello` |
| `JinjaChoiceLoader on: loaders` | the first loader that has the template |

The environment keeps the templates that it has loaded, and loads one again when its
source has changed. `forgetTemplates` forgets them all.

## How a template looks

`environment syntax` has the marks of the language and the rules for the space around
them:

```smalltalk
environment := JinjaEnvironment new.
environment syntax
	lineStatementPrefix: '#';
	variableStart: '${';
	variableEnd: '}'.
(environment templateFromString: ('# for i in range(3)|line ${ i }|# endfor' copyReplaceAll: '|' with: String lf)) render lines.
	"#('line 0' 'line 1' 'line 2')"
```

`trimBlocks: true` and `lstripBlocks: true` do what `trim_blocks` and `lstrip_blocks` do
in Python. `JinjaSyntax` has the others.

## Extensions

These tags of Jinja are only there when the environment is asked for them:

| Extension | Tags | In Python |
| --- | --- | --- |
| `JinjaExpressionStatements` | `do` | `jinja2.ext.do` |
| `JinjaLoopControls` | `break`, `continue` | `jinja2.ext.loopcontrols` |
| `JinjaTranslations` | `trans`, and the functions of gettext | `jinja2.ext.i18n` |
| `JinjaDebugging` | `debug` | `jinja2.ext.debug` |

```smalltalk
environment := JinjaEnvironment new.
environment addExtension: JinjaLoopControls new.
(environment templateFromString: '{% for i in range(9) %}{% if i == 3 %}{% break %}{% endif %}{{ i }}{% endfor %}') render.
	"'012'"
```

For your own tag, make a subclass of `JinjaExtension`.

## One expression

```smalltalk
expression := JinjaEnvironment new expressionFromString: 'price * 2 > limit'.
expression valueWith: { 'price' -> 7. 'limit' -> 10 }. "true"
```

It answers an object, not a text, and nil for a name without a value.

## What a template needs

```smalltalk
requirements := (JinjaTemplate fromString: '{{ title | upper }}{% include "foot.html" %}') requirements.
requirements variables. "#('title')"
requirements templates. "#('foot.html')"
requirements filters.   "#('upper')"
```

`functions` and `tests` are there as well. `hasComputedTemplates` says whether the name
of a template is only known when the template is rendered.

## Errors

All errors are a `JinjaError`. `description` starts with the line, and with the name of the
template when it has one:

```smalltalk
[ (JinjaTemplate fromString: 'Hello {{ user.name }}') render ]
	on: JinjaError
	do: [ :error | error description ].
	"'line 1: ''user'' is undefined'"
```

| Class | When |
| --- | --- |
| `JinjaSyntaxError` | the template can not be read. The message says what was expected |
| `JinjaAssertionError` | the same, for example because a filter does not exist |
| `JinjaTemplateNotFound` | the loader has no such template |
| `JinjaUndefinedError` | something without a value is used |
| `JinjaSecurityError` | the template tries something that is not allowed |
| `JinjaLimitError` | a [limit](safety.md) is reached |
| `JinjaPythonError` | an error of Python, such as `JinjaTypeError` or `JinjaZeroDivisionError` |
| `JinjaUnsupportedError` | something of Python that this library does not have |

`messageText` is the text of the error in Python, or very near to it, and `pythonName` the
name of its class there. `lineNumber`, `templateName` and `sourceLine` say where it is.

An error in your own block or object, for example in a filter, passes through as it is.
