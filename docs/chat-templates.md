# Chat templates

A language model was trained on conversations that were written in one exact form,
with its own marks between the messages. Another form gives no error, only worse
answers. So each model comes with a Jinja template that writes this form. In Python the
method `apply_chat_template` of `transformers` runs it. Here it is a
`JinjaChatTemplate`.

## From the files of a model

Get the files of the model from its page on [Hugging Face](https://huggingface.co/models):
`tokenizer_config.json`, and `chat_template.jinja` when there is one.

```smalltalk
template := JinjaChatTemplate fromDirectory: '/path/to/model' asFileReference.
```

| Message | What it reads |
| --- | --- |
| `fromDirectory:` | the files above, `special_tokens_map.json`, and the folder `additional_chat_templates` |
| `fromFile:` | one `tokenizer_config.json`, or one `chat_template.jinja` |
| `fromConfiguration:` | the dictionary of a `tokenizer_config.json` that you have read |
| `fromString:` | a template |

A `chat_template.jinja` alone does not know the special tokens. Give them with
`specialTokenAt: 'bos_token' put: '<s>'` when the template writes them.

Look at the licence of a model before you put its template into your own project.

## A conversation

```smalltalk
template := JinjaChatTemplate fromString:
	'{% for m in messages %}<|{{ m.role }}|>{{ m.content }}<|end|>{% endfor %}{% if add_generation_prompt %}<|assistant|>{% endif %}'.
conversation := template conversation.
conversation
	system: 'Be brief.';
	user: 'What is Pharo?'.
conversation prompt.
	"'<|system|>Be brief.<|end|><|user|>What is Pharo?<|end|><|assistant|>'"
```

- `prompt` ends where the model starts to answer. In Python this is
  `add_generation_prompt=True`.
- `text` is the whole conversation, without the start of a new answer.
- `textToContinue` ends inside of the last message, so that the model goes on with it. In
  Python this is `continue_final_message=True`. `textToContinue: 'thinking'` does it for
  another field of the message.

`user:`, `assistant:`, `system:` and `role:content:` add a message. `add:` takes the
message itself, as a dictionary or an array of associations, for the fields that some
models know:

```smalltalk
template := JinjaChatTemplate fromString: '{% for m in messages %}[{{ m.role }}: {{ m.content or m.tool_calls | tojson }}]{% endfor %}'.
conversation := template conversation.
conversation
	user: 'Weather in Lille?';
	add: { 'role' -> 'assistant'. 'tool_calls' -> { { 'name' -> 'weather'. 'arguments' -> { 'city' -> 'Lille' } asOrderedDictionary } asOrderedDictionary } };
	add: { 'role' -> 'tool'. 'content' -> 'Rain' }.
conversation text.
	"'[user: Weather in Lille?][assistant: [{""name"": ""weather"", ""arguments"": {""city"": ""Lille""}}]][tool: Rain]'"
```

A template that does not accept the conversation, for example because two messages of the
user follow each other, signals a `JinjaRaisedError` with its own words.

## Tools and documents

`tools:` takes the tools that the model may call, each as a dictionary with its JSON
schema. `documents:` takes the texts that the model may use. Use `OrderedDictionary`: the
template writes the keys in their order, and the model has seen one order only.
`JinjaJsonReader` keeps the order when it reads JSON:

```smalltalk
tools := JinjaJsonReader read: '[{"type": "function", "function": {"name": "weather", "parameters": {"type": "object"}}}]'.
template := JinjaChatTemplate fromString: '{{ tools[0] | tojson }}'.
template conversation
	user: 'Weather in Lille?';
	tools: tools;
	text.
	"'{""type"": ""function"", ""function"": {""name"": ""weather"", ""parameters"": {""type"": ""object""}}}'"
```

Python can also make the schema from a Python function. This has no counterpart here.

## More variables, more templates

`conversation at: 'enable_thinking' put: false` gives a variable that the templates of some
models read.

A model can have several templates. `template names` lists them, and
`conversation templateName: 'rag'` chooses one. Without a name, the template `tool_use` is
taken when there are tools and the model has it, else the template `default`.

## The parts that the model writes

To train a model, one must know which parts of the text are its own. Some templates mark
them with `{% generation %}`. `generatedIntervals` answers their places in `text`, from 1:

```smalltalk
template := JinjaChatTemplate fromString:
	'{% for m in messages %}{% if m.role == "assistant" %}{% generation %}{{ m.content }}{% endgeneration %}{% else %}{{ m.content }}{% endif %}{% endfor %}'.
conversation := template conversation.
conversation
	user: 'Hi';
	assistant: 'Hello'.
conversation generatedIntervals first. "(3 to: 7)"
```

## Dates

Some templates write the date of today. For a text that is the same tomorrow, stop the
clock:

```smalltalk
template := JinjaChatTemplate fromString: '{{ strftime_now("%d %B %Y") }}'.
template environment clock: [ DateAndTime year: 2026 month: 1 day: 3 ].
template conversation
	user: 'Hi';
	text. "'03 January 2026'"
```

The names of days and months are English.

## To the numbers of a model

[pharo-tokenizers](https://github.com/Gabriel-Darbord/pharo-tokenizers) turns the text
into numbers. The text has its special tokens already, so ask for no others:

```smalltalk
tokenizer := TokTokenizer fromFile: '/path/to/model/tokenizer.json'.
encoding := tokenizer encode: conversation prompt addSpecialTokens: false.
encoding ids.
```

This library does not need pharo-tokenizers, and does not load it.

The numbers are those that `apply_chat_template(tokenize=True)` gives with the class
`PreTrainedTokenizerFast`, which follows the file `tokenizer.json`. For
`Phi-4-mini-instruct` and `granite-4.0-micro`, `AutoTokenizer` of `transformers` 5.27.1
takes the class `GPT2Tokenizer`, because the settings of the model name it. This class
replaces a step of the file by another one, so it gives other numbers for some texts.

## Safety

The template of a model is code that somebody else wrote. It runs with all the
[limits](safety.md), and gets copies of the messages. It can not change yours.
