"
I render conversations with the chat templates of many language models, and compare each text with the one of `apply_chat_template` in Python. The scripts of the folder `comparison` of the repository fetch the templates and write the texts.

```smalltalk
(JinjaChatComparison folder: '/tmp/jinja-comparison') run; report
```

For each model and conversation I compare the text, the prompt, the text for a model that continues the last message, and the places of the parts that a model writes. A conversation that Python refuses must be refused here with the same error.
"
Class {
	#name : 'JinjaChatComparison',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'answers',
		'differences',
		'count'
	],
	#category : 'Jinja-Comparison',
	#package : 'Jinja-Comparison'
}

{ #category : 'instance creation' }
JinjaChatComparison class >> folder: aFileReferenceOrPath [

	^ self new setFolder: aFileReferenceOrPath asFileReference
]

{ #category : 'running' }
JinjaChatComparison >> blocks [
	"Answer what does here what each answer of Python is about."

	^ Dictionary
		  with: 'text' -> [ :conversation | conversation text ]
		  with: 'prompt' -> [ :conversation | conversation prompt ]
		  with: 'continued' -> [ :conversation | conversation textToContinue ]
		  with: 'intervals' -> [ :conversation |
				  conversation generatedIntervals asArray collect: [ :each |
						  {
							  each first.
							  each last } ] ]
]

{ #category : 'running' }
JinjaChatComparison >> compare: conversations with: expected of: aModelName using: blocks [

	conversations with: expected do: [ :conversation :answer |
			answer keysAndValuesDo: [ :kind :value |
					| actual |
					count := count + 1.
					actual := self valueOf: [ (blocks at: kind) value: conversation ].
					(self is: value like: actual) ifFalse: [
							differences add: (String lf join: {
										 ('{1}, conversation {2}, {3}' format: {
												  aModelName.
												  (conversations indexOf: conversation).
												  kind }).
										 ('    expected ' , value printString).
										 ('    got      ' , actual printString) }) ] ] ]
]

{ #category : 'accessing' }
JinjaChatComparison >> conversationsWith: aTemplate [

	^ (answers at: 'conversations') collect: [ :each |
			  | conversation |
			  conversation := aTemplate conversation: (each at: 'messages').
			  conversation
				  tools: (each at: 'tools' ifAbsent: [ nil ]);
				  documents: (each at: 'documents' ifAbsent: [ nil ]).
			  each at: 'variables' ifPresent: [ :variables | variables keysAndValuesDo: [ :key :value | conversation at: key put: value ] ].
			  conversation ]
]

{ #category : 'accessing' }
JinjaChatComparison >> count [
	"Answer how many texts, errors and lists of places were compared."

	^ count
]

{ #category : 'accessing' }
JinjaChatComparison >> differences [
	"Answer a text for each difference."

	^ differences
]

{ #category : 'private' }
JinjaChatComparison >> is: aValue like: anotherValue [
	"Two errors are alike when they are of the same kind, and an error that a template raises also has a text."

	aValue isDictionary ifFalse: [ ^ aValue = anotherValue ].
	anotherValue isDictionary ifFalse: [ ^ false ].
	(aValue at: 'error') = (anotherValue at: 'error') ifFalse: [ ^ false ].
	^ (aValue at: 'error') ~= 'TemplateError' or: [ (aValue at: 'message') = (anotherValue at: 'message') ]
]

{ #category : 'accessing' }
JinjaChatComparison >> models [

	^ answers at: 'models'
]

{ #category : 'reporting' }
JinjaChatComparison >> report [

	^ String streamContents: [ :stream |
			  stream nextPutAll: ('{1} answers, {2} different' format: {
						   count.
						   differences size }).
			  differences do: [ :each |
					  stream
						  lf;
						  nextPutAll: each ] ]
]

{ #category : 'running' }
JinjaChatComparison >> run [

	self models keysAndValuesDo: [ :name :expected |
			self
				compare: (self conversationsWith: (self templateOf: name))
				with: expected
				of: name
				using: self blocks ]
]

{ #category : 'running' }
JinjaChatComparison >> runTokens [
	"Compare the numbers of the tokens of each prompt, for the models whose tokenizer is there. The library pharo-tokenizers makes them."

	(JinjaJsonReader readFile: folder / 'chat-tokens.json') keysAndValuesDo: [ :name :expected |
			| tokenizer |
			tokenizer := TokTokenizer fromFile: folder / 'models' / name / 'tokenizer.json'.
			self
				compare: (self conversationsWith: (self templateOf: name))
				with: (expected collect: [ :each | Dictionary with: 'tokens' -> each ])
				of: name
				using: (Dictionary with: 'tokens' -> [ :conversation | (tokenizer encodeWithoutSpecialTokens: conversation prompt) ids ]) ]
]

{ #category : 'initialization' }
JinjaChatComparison >> setFolder: aFileReference [

	folder := aFileReference.
	answers := JinjaJsonReader readFile: folder / 'chats.json'.
	differences := OrderedCollection new.
	count := 0
]

{ #category : 'accessing' }
JinjaChatComparison >> templateOf: aModelName [
	"The clock stands still, at the time that it had in Python."

	| template now |
	now := DateAndTime fromString: (answers at: 'now').
	template := JinjaChatTemplate fromDirectory: folder / 'models' / aModelName.
	template environment clock: [ now ].
	^ template
]

{ #category : 'private' }
JinjaChatComparison >> valueOf: aBlock [
	"Answer the value, or a dictionary with the error, as Python wrote it."

	^ aBlock
		  on: Error
		  do: [ :error |
				  Dictionary
					  with: 'error' -> ((error isKindOf: JinjaError)
							   ifTrue: [ error pythonName ]
							   ifFalse: [ error class name , ' of Pharo' ])
					  with: 'message' -> error messageText ]
]
