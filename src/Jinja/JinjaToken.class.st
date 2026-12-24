"
I am one piece of a template: some text, the start or the end of a tag, a name, a number, an operator.

My `type` is a symbol. An operator is its own type, such as `#'+'`. `position` is where I start in the source.

```smalltalk
(JinjaLexer on: '{{ 1 }}') tokens collect: [ :each | each type ]
	""an OrderedCollection(#variableBegin #integer #variableEnd #eof)""
```
"
Class {
	#name : 'JinjaToken',
	#superclass : 'Object',
	#instVars : [
		'type',
		'value',
		'lineNumber',
		'position'
	],
	#category : 'Jinja-Reading',
	#package : 'Jinja',
	#tag : 'Reading'
}

{ #category : 'describing' }
JinjaToken class >> describe: aSymbol [
	"Answer how an error calls the tokens of a type."

	aSymbol == #blockBegin ifTrue: [ ^ 'begin of statement block' ].
	aSymbol == #blockEnd ifTrue: [ ^ 'end of statement block' ].
	aSymbol == #variableBegin ifTrue: [ ^ 'begin of print statement' ].
	aSymbol == #variableEnd ifTrue: [ ^ 'end of print statement' ].
	aSymbol == #data ifTrue: [ ^ 'template data / text' ].
	aSymbol == #eof ifTrue: [ ^ 'end of template' ].
	^ aSymbol
]

{ #category : 'instance creation' }
JinjaToken class >> type: aSymbol value: anObject lineNumber: anInteger position: anIndex [

	^ self new
		  type: aSymbol
		  value: anObject
		  lineNumber: anInteger
		  position: anIndex
]

{ #category : 'testing' }
JinjaToken >> is: aSymbol [

	^ type == aSymbol
]

{ #category : 'testing' }
JinjaToken >> isEnd [

	^ type == #eof
]

{ #category : 'testing' }
JinjaToken >> isName: aString [

	^ type == #name and: [ value = aString ]
]

{ #category : 'testing' }
JinjaToken >> isNameIn: aCollection [

	^ type == #name and: [ aCollection includes: value ]
]

{ #category : 'accessing' }
JinjaToken >> lineNumber [

	^ lineNumber
]

{ #category : 'accessing' }
JinjaToken >> position [

	^ position
]

{ #category : 'printing' }
JinjaToken >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		nextPut: $(;
		print: type;
		space;
		print: value;
		nextPut: $)
]

{ #category : 'accessing' }
JinjaToken >> text [
	"Answer how I am called in an error."

	^ type == #name
		  ifTrue: [ value ]
		  ifFalse: [ self class describe: type ]
]

{ #category : 'accessing' }
JinjaToken >> type [

	^ type
]

{ #category : 'initialization' }
JinjaToken >> type: aSymbol value: anObject lineNumber: anInteger position: anIndex [

	type := aSymbol.
	value := anObject.
	lineNumber := anInteger.
	position := anIndex
]

{ #category : 'evaluating' }
JinjaToken >> value [

	^ value
]
