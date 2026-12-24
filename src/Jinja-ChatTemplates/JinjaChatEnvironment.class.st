"
I am the environment of chat templates. They are written for the one of Python's `transformers`, so I have the same settings and functions:

- the tags `generation`, `break` and `continue`;
- `raise_exception(message)`, `strftime_now(format)`, and `tojson` as Python's `json.dumps`;
- no escaping for HTML, and no line end after a tag;
- a template can not change the messages.

```smalltalk
| environment |
environment := JinjaChatEnvironment new.
environment clock: [ DateAndTime year: 2026 month: 1 day: 3 ].
(environment templateFromString: '{{ strftime_now(""%d %b %Y"") }} {{ [""<b>""] | tojson }}') render
	""'03 Jan 2026 [""""<b>""""]'""
```
"
Class {
	#name : 'JinjaChatEnvironment',
	#superclass : 'JinjaEnvironment',
	#instVars : [
		'clock'
	],
	#category : 'Jinja-ChatTemplates-Language',
	#package : 'Jinja-ChatTemplates',
	#tag : 'Language'
}

{ #category : 'accessing' }
JinjaChatEnvironment >> clock: aBlock [
	"The block answers the DateAndTime that templates see as now. A test can give one that stands still."

	clock := aBlock
]

{ #category : 'initialization' }
JinjaChatEnvironment >> initialize [

	super initialize.
	clock := [ DateAndTime now ].
	isImmutable := true.
	syntax
		trimBlocks: true;
		lstripBlocks: true.
	self
		autoescape: false;
		addExtension: JinjaGenerationBlocks new;
		addExtension: JinjaLoopControls new;
		addFunctionsOf: JinjaChatFunctions;
		globalAt: 'dict' put: JinjaDictFunction new
]

{ #category : 'accessing' }
JinjaChatEnvironment >> now [

	^ clock value
]
