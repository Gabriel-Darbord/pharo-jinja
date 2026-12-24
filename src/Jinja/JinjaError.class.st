"
I am what goes wrong in a template: when it is read, or when it is rendered.

I know the line and the name of the template, and `description` starts with them. `messageText` is the text that Jinja gives in Python.

```smalltalk
[ (JinjaTemplate fromString: 'Hello {{ name') render ]
	on: JinjaError
	do: [ :error | error description ]
	""'line 1: unexpected end of template, expected ''end of print statement''.'""
```

My subclasses are the exceptions of Jinja, and those of Python that a template can cause. `pythonName` answers how the same exception is called there.
"
Class {
	#name : 'JinjaError',
	#superclass : 'Error',
	#instVars : [
		'lineNumber',
		'templateName',
		'templateSource'
	],
	#category : 'Jinja-Errors',
	#package : 'Jinja',
	#tag : 'Errors'
}

{ #category : 'accessing' }
JinjaError class >> pythonName [
	"Answer the name of the exception that Python signals for the same mistake."

	^ self subclassResponsibility
]

{ #category : 'signaling' }
JinjaError class >> signal: aString line: anInteger template: aNameOrNil source: aSourceOrNil [

	^ self new
		  lineNumber: anInteger;
		  templateName: aNameOrNil;
		  templateSource: aSourceOrNil;
		  signal: aString
]

{ #category : 'accessing' }
JinjaError >> description [

	^ String streamContents: [ :stream |
			  self printPositionOn: stream.
			  stream nextPutAll: (self messageText ifNil: [ self class name ]) ]
]

{ #category : 'testing' }
JinjaError >> hasPosition [

	^ lineNumber isNotNil
]

{ #category : 'accessing' }
JinjaError >> lineNumber [
	"Answer the line of the template, from 1, or nil when no line is to blame."

	^ lineNumber
]

{ #category : 'accessing' }
JinjaError >> lineNumber: anInteger [

	lineNumber := anInteger
]

{ #category : 'printing' }
JinjaError >> printPositionOn: aStream [

	lineNumber ifNil: [ ^ self ].
	aStream
		nextPutAll: 'line ';
		print: lineNumber.
	templateName ifNotNil: [
			aStream
				nextPutAll: ' of ';
				nextPutAll: templateName ].
	aStream nextPutAll: ': '
]

{ #category : 'accessing' }
JinjaError >> pythonName [

	^ self class pythonName
]

{ #category : 'accessing' }
JinjaError >> sourceLine [
	"Answer the text of the line where I happened, or nil when it is not known."

	(templateSource isNil or: [ lineNumber isNil ]) ifTrue: [ ^ nil ].
	^ templateSource lines at: lineNumber ifAbsent: [ nil ]
]

{ #category : 'accessing' }
JinjaError >> templateName [
	"Answer the name the template was loaded by, or nil for a template made from a string."

	^ templateName
]

{ #category : 'accessing' }
JinjaError >> templateName: aStringOrNil [

	templateName := aStringOrNil
]

{ #category : 'accessing' }
JinjaError >> templateSource [

	^ templateSource
]

{ #category : 'accessing' }
JinjaError >> templateSource: aString [

	templateSource := aString
]
