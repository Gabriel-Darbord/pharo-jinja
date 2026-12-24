# Safety

A template can come from the web, or from the files of a language model. So this
library treats every template as one that you do not trust. In Pharo any object can
reach the whole image, and a template that could send any message could do everything.

These rules hold without any setting.

## No message to your objects

A template reads and calls only what the values of Python have. An object of your
program is written with its `printString`, and has no attribute and no method.

Python has a sandbox for this, which is an option and works with a list of what is
forbidden. This library has no such list: what is not allowed does not exist for the
template. `x.__class__`, `x.mro`, `x.class` and `x.perform` have no value: they write nothing, and
doing anything else with them is an error.

A block in the data can not be called either. Only a `JinjaFunction` can.

### Your own objects

Allow the messages that a template may send, for each class:

```smalltalk
environment := JinjaEnvironment new.
environment policy allow: #( #name #size ) of: Class.
environment policy allow: #( #allowed:for: ) of: Object.
(environment templateFromString: '{{ thing.name }}') render: { 'thing' -> Object }.
	"'Object'"
```

- A message without arguments is an attribute: `{{ person.name }}`.
- A message with arguments is a method, with `_` between the parts of the selector:
  `#from:to:` is `{{ calendar.from_to(1, 5) }}`.
- What a class allows, its subclasses allow too.

Allow only messages that answer something and change nothing. The method runs as any
other code of your program: **its time is not limited**, and an object that it answers has
the same rules.

A `printString` can say more than you want to show, and costs what it costs. Give the
template a dictionary when this matters.

## Limits

`environment limits` has these, and reaching one is a `JinjaLimitError`:

| Limit | At first | What it bounds |
| --- | ---: | --- |
| `duration` | 10 seconds | the time of one rendering, and of the constants while a template is prepared |
| `maximumMemory` | 500 million bytes | how much the image grows meanwhile |
| `maximumSize` | 10 million | the characters of the output, and the size of each value |
| `maximumRange` | 100,000 | the length of a `range` |
| `maximumDepth` | 400 | macros, includes and values inside of each other |
| `maximumDigits` | 100,000 | the digits of an integer |

```smalltalk
environment := JinjaEnvironment new.
environment limits
	duration: 1 second;
	maximumSize: 100000.
(environment templateFromString: '{{ "x" * 5 }}') render. "'xxxxx'"
```

The limits are looked at each time a template repeats something. A value that would be too
large is refused before it is made. Other processes of the image count for the memory
too, so raise `maximumMemory` when they need much.

The limits do not cover your own filters, functions and objects.

### While a template is prepared

`templateFromString:` computes the constant parts of a template, such as `{{ "x" * 5 }}`.
All of them together have the limits of the environment, and at most one second. What is
over a limit then is left for the rendering, so preparing a template never signals a
`JinjaLimitError`. The rest of the work is reading the source, and takes time in proportion to its length.
Check the length of a source that comes from the web.

Only a template with very much to compute, or an image that is stopped meanwhile, uses up
that second. Then the speed of the computer decides which constants are computed first. A
few odd expressions give another result when they are left for the rendering, as
[What differs from Python](differences.md#small-things) says.

### Keys that are chosen to be slow

A template can not choose keys that make a dictionary or a set slow, nor names that make
its preparation slow. The place of a key depends on random numbers, which an image draws
when the library is loaded into it. A place that gets crowded all the same is divided with
a second hash.

The numbers stay in the image when it is saved. If you give the image itself to others,
draw new ones in it, and make all templates and environments anew after that:

```smalltalk
JinjaKeyTable drawNumbers.
```

This is for the dictionaries and sets that a template makes. A `Dictionary` or a `Set`
that your program fills with keys from outside is one of Pharo, and is as slow as such
keys make it.

### Between two looks at the time

One operation on one long text, such as `urlize` or `pprint`, runs to its end before the
time is looked at again. With a text of 10 million characters this can take some
seconds. Lower `maximumSize` when this is too long for you.

A tuple that is the key of a dictionary, or an element of a set, has at most one million
characters and elements, with those of the tuples inside of it. A larger one is a
`JinjaLimitError`.

## Escaping for HTML

`{{ name }}` writes `<` as `&lt;`, so a name can not bring its own tags into a page. This
is on for:

- a template that is made from a string;
- a template whose name ends in `.html`, `.htm` or `.xml`.

It is off for all other names, such as `mail.txt`. **Python does the opposite by
default**: there it is off until somebody asks for it. These choose something else:

```smalltalk
environment := JinjaEnvironment new.
environment autoescape: false.
environment autoescapeWhen: [ :name | name isNil or: [ name endsWith: '.page' ] ].
```

In a template, `{{ text | safe }}` writes a text as it is, and
`{% autoescape false %}…{% endautoescape %}` changes the rule for a part.

Escaping makes a text safe between tags and inside of an attribute with quotes. It does
not make it safe inside of `<script>`: use `{{ value | tojson }}` there. And it does not
look at the address of a link: check yourself that it does not start with `javascript:`.

## What is tested

The tests in `JinjaSandboxTest` and `JinjaLimitTest` try the ways out of Jinja's sandbox
that its [security advisories](https://github.com/pallets/jinja/security/advisories) name:
`str.format`, `str.format_map`, a format method stored in a variable, the filter
`attr`, attributes with `__`, and keys with spaces in `xmlattr`. They also try what makes
sense in Pharo, such as `class`, `perform:`, a block, very long repetitions, and a
template that includes itself.

If you find a way out, please open an issue that says only that you found one, and not how. Then
the details can go another way than in public.
