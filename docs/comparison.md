# Comparison with Python

A template that gives another text than in Python gives no error, so this library is
compared with Python. A difference is a fault of this library, or it is written down with
its reason.

## What is compared

| | Where it comes from | What must be the same |
| --- | --- | --- |
| Tests of Jinja | the tests of Jinja 3.1.6 | the text or the value, or the kind and the line of the error |
| Random templates | [`random_templates.py`](../comparison/random_templates.py) | the same |
| Chat templates | the models in [`chat_models.json`](../comparison/chat_models.json) with the conversations in [`conversations.py`](../comparison/conversations.py) | the text, byte for byte, or an error |
| Tokens | the first seven of these models | the numbers of `apply_chat_template(tokenize=True)` |

- **Tests of Jinja.** They run in Python as they are. A plugin of pytest writes down each
  template with its settings, its data and its result, and Pharo does the same again. Tests
  without a template are [left out by name](jinja-tests.md), with the reason.
- **Random templates.** They come from a grammar with every statement, operator, filter and
  test. About half of them end with an error, because their data do not fit.
- **Chat templates.** Each template gets every conversation: with and without a system
  message, tools and their answers, many turns, empty texts, other alphabets, and wrong
  ones that a template must refuse. Each one is written as a prompt, as a whole text, and
  as a text to continue. The reference is `transformers` 5.27.1.

The files of others are fetched, each at a fixed revision. They are not in this repository.

## Run it

This needs Python 3.13. The files take about 140 MB, and the Python libraries more:

```bash
comparison/references.sh /tmp/jinja-comparison
```

Then, in an image with the group `Comparison` of the baseline:

```smalltalk
(JinjaComparison file: '/tmp/jinja-comparison/jinja-tests.json') run; report.
(JinjaComparison file: '/tmp/jinja-comparison/random-templates.jsonl') run; report.
(JinjaChatComparison folder: '/tmp/jinja-comparison') run; report.
(JinjaChatComparison folder: '/tmp/jinja-comparison') runTokens; report.
```

A report counts the cases, those that are different on purpose, and those that are
different, and shows the last ones. `known` answers the reasons of the ones on purpose.

For other random templates, use a new folder and `--seed=N`:

```bash
comparison/references.sh /tmp/jinja-other-seed --seed=7
```

## Different on purpose

`JinjaComparison class >> #knownDifferences` has the list for the tests of Jinja, and
`reasonFor:difference:` the reasons that hold everywhere:

- Complex numbers and bytes are refused by name.
- The size of a value is limited. Python computes some of these values.
- Jinja has a wrong error for a missing filter with named arguments in a condition.
- An undefined value has attributes for programs in Python, such as `_undefined_name`.
- The tag `debug` writes one name on each line, and no addresses in memory.
- The sandbox is always on, so no template reads `__class__`.
- An object of the program has no `__int__`.
- The numbers of the filter `random` are random.

[What differs from Python](differences.md) also lists what the random templates do not
reach.
