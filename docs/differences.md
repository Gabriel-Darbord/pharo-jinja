# What differs from Python

The reference is Jinja 3.1.6 with MarkupSafe 3.0.3 on Python 3.13, in its sandbox. A
template gives the same text here, or an error of the same kind on the same line, except
for what this page lists.

## Other defaults

- **Escaping for HTML is on** for a template that is made from a string or that is named
  `.html`, `.htm` or `.xml`. In Python, `Template(…)` and `Environment()` do not escape
  until they are asked. `environment autoescape: false` gives their behaviour.
- **The sandbox is always on.** There is no way to run a template without it.
- **There are limits** for the time, the memory and the size. A template that is over one
  signals `JinjaLimitError`. See [Safety](safety.md).

## Left out, with an error that names it

- Everything that is asynchronous.
- Complex numbers, for example `(-1) ** 0.5`, and bytes, for example `'a'.encode()`.
- `float.hex`, `float.fromhex`, `int.to_bytes` and `int.from_bytes`.
- Characters by their name in a string, as `'\N{BULLET}'`.
- Directives of `strftime_now` on which C libraries do not agree.

## Left out

- The attribute `mapping` of what `keys()`, `values()` and `items()` answer.
- The bytecode cache, native types, the compiler to modules of Python, and loaders for
  packages of Python.
- What `dict` has in Python because it is a class, such as `dict.fromkeys`.
- `policies` of an environment. `JinjaTranslations trims: true` replaces the one for
  `trimmed`.
- The search for texts to translate in the sources of templates.
- Python functions as tools of a chat template.
- `chat_template.json` of models that also see images. Give its text to `fromString:`.

## Objects of the program

- A collection that the program gave can not be changed by the template. In Python,
  `{% do items.append(1) %}` changes the list of the program.
- An object of another class is written with `printString`, and compared with its own `=`.
- For an attribute that is allowed, `person.name()` is the same as `person.name`.
- A `Dictionary` has no order. Use `OrderedDictionary`.
- A template can not reach `__class__` or any other name with `__`. In Python's sandbox
  they can not be reached either, but a program can.
- Addresses in memory are not written, as in `<function f at 0x10…>`.

## Where Jinja does something strange

Most of the strange cases are the same here, because templates may depend on them. For
example, `else` of a `for` runs when the first round ends with `continue`. These are not
the same:

- `{% include "a" without context %}` inside of a macro, a `call`, a `filter` or the block
  form of `set`: Jinja writes the text at once, before the text around it. Here it stays
  in its place.
- When `break` leaves a part with its own `autoescape`, the rule from outside holds again.
  In Jinja it does not.
- An unknown filter with named arguments in the condition of an `if` is an error that says
  so. Jinja has another error by mistake.
- `import` of the same template runs it once for each rendering.

## Small things

- The text of an error is the one of Python in nearly all cases. An exception is a method
  that is called with too few or too many arguments: the kind is the same, and the text
  is another one.
- When two arguments of one call are wrong, the error can be about the other one.
- Where Python signals its own `RuntimeError` or `SyntaxError`, the error here is the one
  of Jinja, `JinjaRuntimeError` or `JinjaSyntaxError`. This is so for `cycler()` without
  items, for a dictionary that changes its size in a loop, and for the same argument name
  twice in a macro or in a call.
- `{% autoescape x %}` looks at `x` at once. Jinja looks at it when something in the block
  is written. So with `JinjaStrictUndefined` and an `x` without a value, an empty block is
  an error here and not in Python.
- A constant part that gives `inf` or `nan`, as in `{{ "{:e}".format("nan" | float) }}`,
  works here. Jinja writes it into its Python code as a name, and signals a `NameError`.
- Jinja computes constants before the rendering, and a few odd expressions have another
  result there: `{{ (-3) ** 8 is odd }}` is 1 and not -1, and `{{ (1.5)[0:] }}` is empty
  and not a `JinjaTypeError`. It is the same here. But when the constants of one template
  need more than a second, the later ones are left for the rendering, and have the other
  result. See [Safety](safety.md#while-a-template-is-prepared).
- When a list has more than 63 elements, and some of them can not be compared, `sort` can
  name another pair than Python in its error.
- `{% debug %}` writes one name on each line.
- `x is sameas y` is true for equal numbers and strings of the same type. Python answers
  what its memory happens to hold.
- Sets that a method of a set makes can not be changed.
- `{% include x %}` needs a name, a template, or a list of them. For a list with something
  else in it, or a dictionary, the error can be another one than in Python, or `ignore
  missing` can decide otherwise.
- Arguments that Python only takes by name are also taken by position. The `count` of
  `replace` can also be given by name for a text that is safe for HTML.
- `random` and `lipsum` use the random numbers of Pharo.
- Characters are those of Unicode 15.1, as in Python 3.13, in every version of Pharo.
