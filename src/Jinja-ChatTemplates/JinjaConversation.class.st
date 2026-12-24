"
I am a conversation with a language model: messages, and the tools and documents that the model may use. I answer the text for the model, as `apply_chat_template` of Python's `transformers` does.

```smalltalk
| template conversation |
template := JinjaChatTemplate fromString: '{% for m in messages %}<{{ m.role }}>{{ m.content }}{% endfor %}{% if add_generation_prompt %}<assistant>{% endif %}'.
conversation := template conversation.
conversation system: 'Be brief.'; user: 'What is Pharo?'.
conversation prompt. ""'<system>Be brief.<user>What is Pharo?<assistant>'""
conversation assistant: 'A language'.
conversation text. ""'<system>Be brief.<user>What is Pharo?<assistant>A language'""
```

- `prompt` ends where the model starts to answer.
- `text` has the whole conversation, to train a model.
- `textToContinue` ends inside of the last message, for the model to go on with it.

A message is a dictionary, or an array of associations. What a template reads from it depends on the model.
"
Class {
	#name : 'JinjaConversation',
	#superclass : 'Object',
	#instVars : [
		'template',
		'messages',
		'tools',
		'documents',
		'variables',
		'templateName'
	],
	#category : 'Jinja-ChatTemplates-Conversations',
	#package : 'Jinja-ChatTemplates',
	#tag : 'Conversations'
}

{ #category : 'accessing' }
JinjaConversation class >> reasoningFields [
	"Answer the names under which programs give the reasoning of a model. The first is the one that most templates read."

	^ #( 'reasoning_content' 'thinking' 'reasoning' )
]

{ #category : 'accessing' }
JinjaConversation class >> reservedNames [

	^ #( 'messages' 'tools' 'documents' 'add_generation_prompt' )
]

{ #category : 'instance creation' }
JinjaConversation class >> with: aChatTemplate [

	^ self new setTemplate: aChatTemplate
]

{ #category : 'messages' }
JinjaConversation >> add: aMessage [
	"The message is a dictionary, or an array of associations, with the names that the template reads."

	^ messages add: aMessage
]

{ #category : 'messages' }
JinjaConversation >> addAll: aCollection [

	^ messages addAll: aCollection
]

{ #category : 'messages' }
JinjaConversation >> assistant: aString [

	self role: 'assistant' content: aString
]

{ #category : 'accessing' }
JinjaConversation >> at: aString put: aValue [
	"Give a variable that the template of some models reads, such as `enable_thinking`."

	(self class reservedNames includes: aString) ifTrue: [
		JinjaValueError signal: ('{1} has a message of its own in a conversation' format: { (JinjaText quote: aString) }) ].
	^ variables at: aString put: aValue
]

{ #category : 'private' }
JinjaConversation >> chosenTemplate [

	^ template templateNamed: (templateName ifNil: [ template defaultNameWithTools: tools isNotNil ])
]

{ #category : 'private' }
JinjaConversation >> dataWith: aCollection asksForAnswer: aBoolean [

	| data |
	data := OrderedDictionary new.
	data addAll: template specialTokens.
	variables keysAndValuesDo: [ :key :value | data at: key put: (JinjaPlainData from: value) ].
	data
		at: 'messages' put: aCollection;
		at: 'tools' put: self preparedTools;
		at: 'documents' put: self preparedDocuments;
		at: 'add_generation_prompt' put: aBoolean.
	^ data
]

{ #category : 'accessing' }
JinjaConversation >> documents [

	^ documents
]

{ #category : 'accessing' }
JinjaConversation >> documents: aCollection [
	"Give the texts that the model may use, most often as dictionaries with a `title` and a `text`."

	documents := aCollection
]

{ #category : 'rendering' }
JinjaConversation >> generatedIntervals [
	"Answer where in my text the parts are that a model writes itself, which the template puts between `{% generation %}` and `{% endgeneration %}`. A program that trains a model learns from these only."

	| run |
	run := self newRun.
	self render: self preparedMessages asksForAnswer: false in: run.
	^ run marks select: [ :each | each key = #generation ] thenCollect: [ :each | each value ]
]

{ #category : 'initialization' }
JinjaConversation >> initialize [

	super initialize.
	messages := OrderedCollection new.
	variables := OrderedDictionary new
]

{ #category : 'accessing' }
JinjaConversation >> messages [
	"Answer the messages as they were given."

	^ messages
]

{ #category : 'private' }
JinjaConversation >> newRun [

	^ JinjaRun in: template environment
]

{ #category : 'private' }
JinjaConversation >> prepare: aMessage [
	"Leave out what is nil, because a template often writes it as `None`, and give the reasoning under each name that templates read."

	| result reasoning |
	result := JinjaDict new.
	reasoning := self class reasoningFields
		             detect: [ :each | (aMessage at: each ifAbsent: [ nil ]) isNotNil ]
		             ifFound: [ :each | aMessage at: each ]
		             ifNone: [ nil ].
	reasoning ifNotNil: [ result at: 'thinking' put: reasoning ].
	aMessage keysAndValuesDo: [ :key :value | value ifNotNil: [ result at: key put: value ] ].
	reasoning ifNotNil: [ result at: 'reasoning_content' put: reasoning ].
	^ result
]

{ #category : 'private' }
JinjaConversation >> preparedDocuments [

	documents ifNil: [ ^ nil ].
	^ JinjaPlainData
		  dictionariesFrom: documents
		  ifNone: [ JinjaTypeError signal: 'Documents should be a list of dicts with ''title'' and ''text'' keys!' ]
]

{ #category : 'private' }
JinjaConversation >> preparedMessages [
	"Answer copies of the messages, changed as `apply_chat_template` does."

	messages ifEmpty: [ JinjaValueError signal: 'Cannot apply chat template to an empty conversation. Provide at least one message.' ].
	^ (JinjaPlainData
		   dictionariesFrom: messages
		   ifNone: [ :each | JinjaTypeError signal: 'Chat messages should be dictionaries, but got ' , each printString ]) collect: [
		  :each | self prepare: each ]
]

{ #category : 'private' }
JinjaConversation >> preparedTools [

	tools ifNil: [ ^ nil ].
	^ JinjaPlainData dictionariesFrom: tools ifNone: [ JinjaValueError signal: 'a tool must be the dictionary of its JSON schema' ]
]

{ #category : 'rendering' }
JinjaConversation >> prompt [
	"Answer the text of the conversation with the start of an answer, for the model to go on."

	^ self render: self preparedMessages asksForAnswer: true in: self newRun
]

{ #category : 'private' }
JinjaConversation >> render: aCollection asksForAnswer: aBoolean in: aRun [

	| chosen |
	chosen := self chosenTemplate.
	^ aRun render: chosen in: (chosen newContextIn: aRun data: (self dataWith: aCollection asksForAnswer: aBoolean))
]

{ #category : 'messages' }
JinjaConversation >> role: aString content: aContent [
	"The content is a text, or an array of dictionaries for a model that takes pictures or other parts."

	self add: {
			('role' -> aString).
			('content' -> aContent) }
]

{ #category : 'initialization' }
JinjaConversation >> setTemplate: aChatTemplate [

	template := aChatTemplate
]

{ #category : 'messages' }
JinjaConversation >> system: aString [

	self role: 'system' content: aString
]

{ #category : 'accessing' }
JinjaConversation >> template [

	^ template
]

{ #category : 'accessing' }
JinjaConversation >> templateName: aString [
	"A model can have several templates. Without a name, it is `tool_use` when there are tools and the model has it, or else `default`."

	templateName := aString
]

{ #category : 'rendering' }
JinjaConversation >> text [
	"Answer the text of the whole conversation, as a model sees it when it is trained."

	^ self render: self preparedMessages asksForAnswer: false in: self newRun
]

{ #category : 'rendering' }
JinjaConversation >> textToContinue [
	"Answer the text up to the end of the last message, for the model to continue that message."

	^ self textToContinue: 'content'
]

{ #category : 'rendering' }
JinjaConversation >> textToContinue: aField [
	"The model goes on with this field of the last message, such as `thinking`."

	| continuation text |
	continuation := JinjaContinuation of: self preparedMessages field: aField source: self chosenTemplate source.
	text := self render: continuation messages asksForAnswer: false in: self newRun.
	^ continuation cut: text
]

{ #category : 'accessing' }
JinjaConversation >> tools [

	^ tools
]

{ #category : 'accessing' }
JinjaConversation >> tools: aCollection [
	"Give the tools that the model may call, each as the dictionary of its JSON schema. A template can have a text for no tools, and another one for an empty list."

	tools := aCollection
]

{ #category : 'messages' }
JinjaConversation >> user: aString [

	self role: 'user' content: aString
]
