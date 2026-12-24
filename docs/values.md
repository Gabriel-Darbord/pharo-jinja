# Values

A template thinks in the values of Python. This table says which Pharo object is seen
as which value, and how it is written.

| Pharo | Python | Written as |
| --- | --- | --- |
| `nil` | `None` | `None` |
| `true`, `false` | `True`, `False`, which count as 1 and 0 | `True`, `False` |
| `Integer` | `int`, of any size | `42` |
| `Float` | `float` | `1.0`, `1e+16`, `nan`, `inf` |
| `Fraction`, `ScaledDecimal` | `float` | `0.5` |
| `String`, `Symbol` | `str` | the text itself, and `'text'` inside of a list |
| `Character` | `str` with one character | the same |
| `Text` | `str`, without its styles | the same |
| `JinjaMarkup` | `Markup`, a text that is not escaped again | the text itself |
| `Array`, `OrderedCollection` and other sequences | `list` | `[1, 'a', None]` |
| `JinjaTuple` | `tuple` | `(1, 2)` |
| `Interval` | `list` | `[1, 2, 3]` |
| `Dictionary`, `OrderedDictionary` | `dict` | `{'a': 1}` |
| `Set` | `set` | `{1, 2}` |
| other collections | `list` | `[1, 2]` |
| `JinjaFunction` | a function | `<function …>` |
| any other object | an object without attributes | its `printString` |

- **Order.** A `Dictionary` of Pharo has no order, and a `dict` of Python has. Use an
  `OrderedDictionary` when the template goes through it.
- **Symbols and strings** are the same text. A template that asks for `user.name` finds
  the key `'name'` and the key `#name`.
- **Attributes and elements.** For a dictionary, `user.name` and `user['name']` find the
  same value. A key that has the name of a method of `dict`, such as `items`, is found with
  `user['items']`. This is the same in Python.
- **Nothing of yours changes.** A template can change the lists that it made itself. It
  can not change a collection that the program gave: `append` on it is a
  `JinjaSecurityError`.
- **Methods.** Texts, lists, dictionaries and the other values have the methods of
  Python: `'a,b'.split(',')`, `name.upper()`, `d.items()`. Messages of Pharo, such as
  `asUppercase`, are not there.

## What an expression answers

`JinjaExpression` answers objects, not texts. A list that the template made is a
`JinjaList`, a tuple a `JinjaTuple`, a dictionary a `JinjaDict`, a set that a method of a
set makes a `JinjaSet`, and a marked text a `JinjaMarkup`. An undefined value is nil.

- `JinjaList`, `JinjaTuple` and `JinjaMarkup` are collections and strings of Pharo, with
  some more messages.
- `JinjaSet` is a collection that can not be changed. `collect:`, `select:`, `copy` and
  `asSet` answer a `Set`. To compare the two, ask the `JinjaSet`: `aJinjaSet = aSet` is
  true for the same elements, and `aSet = aJinjaSet` is always false.
- `JinjaDict` is no `Dictionary`: its keys are those of Python, where 1 and `True` are the
  same. It has `at:`, `at:ifAbsent:`, `at:put:`, `keys`, `values`, `associations` and
  `keysAndValuesDo:`. For the other messages, and to compare it, ask for
  `asOrderedDictionary` or `asDictionary`.

## Your own objects

A template sees an object of another class, but can not send it any message until
you allow it. See [Safety](safety.md#your-own-objects).

An object can also show itself as another value. Give its class the method
`asJinjaValue`, which answers for example a dictionary:

```smalltalk
Person >> asJinjaValue

	^ { 'name' -> name. 'age' -> age } asOrderedDictionary
```

## Numbers

Numbers count as in Python, not as in Pharo:

| Template | Result |
| --- | --- |
| `7 / 2` | `3.5`, never a fraction |
| `7 // 2`, `-7 // 2` | `3`, `-4` |
| `-7 % 3` | `2` |
| `2 ** 0.5` | `1.4142135623730951` |
| `1 + 2 * 3` | `7`, with the priorities of Python |
| `0.1 + 0.2` | `0.30000000000000004` |
| `1 / 0` | `JinjaZeroDivisionError` |
