"
I turn a conversation into the text that a language model was trained on. Each model has its own template for this, in the file `tokenizer_config.json` or `chat_template.jinja` that comes with it.

```smalltalk
| template |
template := JinjaChatTemplate fromString:
	'{{ bos_token }}{% for message in messages %}[{{ message.role }}] {{ message.content }} {% endfor %}{% if add_generation_prompt %}[assistant]{% endif %}'.
template specialTokenAt: 'bos_token' put: '<s>'.
template conversation
	user: 'Hello';
	prompt
	""'<s>[user] Hello [assistant]'""
```

For a real model, use `fromDirectory:` with the folder of its files. I prepare a template once, so keep me for all conversations.

The template comes from somebody else. It runs with the limits and the sandbox of my `environment`, and sees only copies of the messages.
"
Class {
	#name : 'JinjaChatTemplate',
	#superclass : 'Object',
	#instVars : [
		'sources',
		'templates',
		'specialTokens',
		'environment'
	],
	#category : 'Jinja-ChatTemplates-Conversations',
	#package : 'Jinja-ChatTemplates',
	#tag : 'Conversations'
}

{ #category : 'instance creation' }
JinjaChatTemplate class >> fromConfiguration: aDictionary [
	"The dictionary is what the `tokenizer_config.json` of a model holds."

	^ self new
		  readConfiguration: aDictionary;
		  yourself
]

{ #category : 'instance creation' }
JinjaChatTemplate class >> fromDirectory: aFileReferenceOrPath [
	"The directory has the files of a model, under the names that they have on Hugging Face."

	^ self new
		  readDirectory: aFileReferenceOrPath asFileReference;
		  yourself
]

{ #category : 'instance creation' }
JinjaChatTemplate class >> fromFile: aFileReferenceOrPath [
	"The file is a `tokenizer_config.json`, or a `chat_template.jinja`, which has no special tokens."

	| file |
	file := aFileReferenceOrPath asFileReference.
	file extension = 'json' ifTrue: [ ^ self fromConfiguration: (JinjaJsonReader readFile: file) ].
	^ self new
		  readTemplate: file named: 'default';
		  yourself
]

{ #category : 'instance creation' }
JinjaChatTemplate class >> fromString: aString [

	^ self new
		  sourceNamed: 'default' put: aString;
		  yourself
]

{ #category : 'conversations' }
JinjaChatTemplate >> conversation [
	"Answer an empty conversation that I will render."

	^ JinjaConversation with: self
]

{ #category : 'conversations' }
JinjaChatTemplate >> conversation: messages [
	"Answer a conversation with these messages, each a dictionary or an array of associations."

	^ self conversation
		  addAll: messages;
		  yourself
]

{ #category : 'accessing' }
JinjaChatTemplate >> defaultName [

	^ 'default'
]

{ #category : 'accessing' }
JinjaChatTemplate >> defaultNameWithTools: hasTools [

	^ (hasTools and: [ sources includesKey: 'tool_use' ])
		  ifTrue: [ 'tool_use' ]
		  ifFalse: [ self defaultName ]
]

{ #category : 'accessing' }
JinjaChatTemplate >> environment [
	"Answer what my templates have in common: their functions, their limits and their clock."

	^ environment
]

{ #category : 'private' }
JinjaChatTemplate >> failToFind: aString [

	JinjaValueError signal: (sources isEmpty
			 ifTrue: [ 'this model has no chat template' ]
			 ifFalse: [
					 'this model has no chat template named {1}, but it has {2}' format: {
							 (JinjaText quote: aString).
							 (', ' join: self names) } ])
]

{ #category : 'initialization' }
JinjaChatTemplate >> initialize [

	super initialize.
	sources := OrderedDictionary new.
	specialTokens := OrderedDictionary new.
	templates := Dictionary new.
	environment := JinjaChatEnvironment new
]

{ #category : 'accessing' }
JinjaChatTemplate >> names [
	"Answer the names of my templates. Most models have only `default`."

	^ sources keys asArray
]

{ #category : 'printing' }
JinjaChatTemplate >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: (', ' join: self names);
		nextPut: $)
]

{ #category : 'reading' }
JinjaChatTemplate >> readConfiguration: aDictionary [
	"Take the templates and the special tokens out of what a `tokenizer_config.json` holds."

	aDictionary at: 'chat_template' ifPresent: [ :value | self readTemplates: value ].
	self readTokens: aDictionary
]

{ #category : 'reading' }
JinjaChatTemplate >> readConfiguration: aDictionary from: aFileReference [
	"An old configuration does not say what its tokens are. Then a file of its own can name the special ones."

	| tokens |
	self readConfiguration: aDictionary.
	tokens := aFileReference / 'special_tokens_map.json'.
	((aDictionary includesKey: 'added_tokens_decoder') not and: [ tokens exists ]) ifTrue: [
		self readTokens: (JinjaJsonReader readFile: tokens) ]
]

{ #category : 'reading' }
JinjaChatTemplate >> readDirectory: aFileReference [
	"A template in a file of its own is used instead of the one in the configuration."

	| configuration file directory |
	configuration := aFileReference / 'tokenizer_config.json'.
	configuration exists ifTrue: [ self readConfiguration: (JinjaJsonReader readFile: configuration) from: aFileReference ].
	file := aFileReference / 'chat_template.jinja'.
	directory := aFileReference / 'additional_chat_templates'.
	(file exists or: [ directory exists ]) ifTrue: [ sources removeAll ].
	file exists ifTrue: [ self readTemplate: file named: self defaultName ].
	directory exists ifTrue: [
			directory files
				select: [ :each | each extension = 'jinja' ]
				thenDo: [ :each | self readTemplate: each named: each basenameWithoutExtension ] ]
]

{ #category : 'reading' }
JinjaChatTemplate >> readTemplate: aFileReference named: aString [

	self sourceNamed: aString put: (aFileReference readStreamDo: [ :stream | stream upToEnd ])
]

{ #category : 'reading' }
JinjaChatTemplate >> readTemplates: aValue [
	"A model with several templates has a list of dictionaries."

	aValue ifNil: [ ^ self ].
	aValue isString ifTrue: [ ^ self sourceNamed: self defaultName put: aValue ].
	aValue isDictionary ifTrue: [ ^ aValue keysAndValuesDo: [ :name :source | self sourceNamed: name put: source ] ].
	aValue do: [ :each | self sourceNamed: (each at: 'name') put: (each at: 'template') ]
]

{ #category : 'reading' }
JinjaChatTemplate >> readToken: aValue named: aString [
	"The value can also be a setting, such as the one of `add_bos_token`, or nil."

	| token |
	token := aValue isDictionary
		         ifTrue: [ aValue at: 'content' ifAbsent: [ nil ] ]
		         ifFalse: [ aValue ].
	token isString ifTrue: [ specialTokens at: aString put: token ]
]

{ #category : 'reading' }
JinjaChatTemplate >> readTokens: aDictionary [
	"The name of a special token ends in `_token`. A model can add others under `extra_special_tokens`."

	aDictionary keysAndValuesDo: [ :name :value | (name endsWith: '_token') ifTrue: [ self readToken: value named: name ] ].
	aDictionary
		at: 'extra_special_tokens'
		ifPresent: [ :tokens |
		tokens isDictionary ifTrue: [ tokens keysAndValuesDo: [ :name :value | self readToken: value named: name ] ] ]
]

{ #category : 'accessing' }
JinjaChatTemplate >> source [

	^ self sourceNamed: self defaultName
]

{ #category : 'accessing' }
JinjaChatTemplate >> sourceNamed: aString [

	^ sources at: aString ifAbsent: [ self failToFind: aString ]
]

{ #category : 'accessing' }
JinjaChatTemplate >> sourceNamed: aString put: aSource [

	templates removeKey: aString ifAbsent: [ ].
	^ sources at: aString put: aSource
]

{ #category : 'accessing' }
JinjaChatTemplate >> specialTokenAt: aString put: aToken [

	^ specialTokens at: aString put: aToken
]

{ #category : 'accessing' }
JinjaChatTemplate >> specialTokens [
	"Answer the texts that have a name in the templates, such as `bos_token`."

	^ specialTokens
]

{ #category : 'accessing' }
JinjaChatTemplate >> templateNamed: aString [
	"Answer the JinjaTemplate. It is prepared the first time, and used for every conversation."

	^ templates at: aString ifAbsentPut: [ environment templateFromString: (self sourceNamed: aString) ]
]
