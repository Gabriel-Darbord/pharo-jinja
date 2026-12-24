"
I am one rendering that Python did. I do the same here and compare. The file comparison/cases.py of the repository writes me as JSON, and says what my fields are.

	(JinjaCase on: (STONJSON fromString: '{
		""test"": ""example"", ""number"": 1, ""kind"": ""render"", ""environment"": {}, ""templates"": {}, ""name"": null,
		""source"": ""{{ 7 // 2 }}"", ""data"": {""dict"": []}, ""result"": {""text"": ""3""}}')) difference
		""nil""

The answer is nil when both give the same text, or an error of the same kind. An error of the syntax must also have the same line.
"
Class {
	#name : 'JinjaCase',
	#superclass : 'Object',
	#instVars : [
		'fields',
		'reader'
	],
	#category : 'Jinja-Comparison',
	#package : 'Jinja-Comparison'
}

{ #category : 'instance creation' }
JinjaCase class >> on: aDictionary [

	^ self new setFields: aDictionary
]

{ #category : 'comparing' }
JinjaCase >> difference [
	"Answer nil, or a text that says what is different."

	| outcome |
	outcome := self outcome.
	^ (self isExpected: outcome) ifFalse: [
			  'expected {1}, got {2}' format: {
					  (self printOutcome: self expected).
					  (self printOutcome: outcome) } ]
]

{ #category : 'accessing' }
JinjaCase >> expected [
	"Answer what Python made of it: a dictionary with a text, a value, or an error with its message and line."

	^ fields at: 'result'
]

{ #category : 'accessing' }
JinjaCase >> fields [

	^ fields
]

{ #category : 'comparing' }
JinjaCase >> hasSameMessage [
	"Answer whether an error also has the text that it has in Python."

	^ (self expected at: 'message' ifAbsent: [ nil ]) = (self outcome at: 'message' ifAbsent: [ nil ])
]

{ #category : 'comparing' }
JinjaCase >> isExpected: anOutcome [

	^ #( 'text' 'value' 'compiled' 'error' 'line' ) allSatisfy: [ :each |
		  (self expected at: each ifAbsent: [ nil ]) = (anOutcome at: each ifAbsent: [ nil ]) ]
]

{ #category : 'running' }
JinjaCase >> note: anError in: outcome [

	outcome
		at: 'error' put: ((anError isKindOf: JinjaError)
				 ifTrue: [ anError pythonName ]
				 ifFalse: [ anError class name , ' of Pharo' ]);
		at: 'message' put: anError messageText.
	(anError isKindOf: JinjaSyntaxError) ifTrue: [ outcome at: 'line' put: anError lineNumber ]
]

{ #category : 'accessing' }
JinjaCase >> number [

	^ fields at: 'number'
]

{ #category : 'running' }
JinjaCase >> outcome [
	"Answer what comes out here, as Python wrote it."

	| outcome |
	outcome := Dictionary new.
	[ self runInto: outcome ]
		on: Error
		do: [ :error | self note: error in: outcome ].
	^ outcome
]

{ #category : 'printing' }
JinjaCase >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		nextPutAll: self test;
		space;
		print: self number
]

{ #category : 'printing' }
JinjaCase >> printOutcome: aDictionary [

	aDictionary at: 'error' ifPresent: [ :name |
			^ '{1} {2} ({3})' format: {
					  name.
					  (aDictionary at: 'line' ifAbsent: [ '' ]).
					  (aDictionary at: 'message' ifAbsent: [ '' ]) } ].
	^ aDictionary values first printString
]

{ #category : 'running' }
JinjaCase >> runExpressionInto: outcome [

	| expression |
	expression := reader environment expressionFromString: self source.
	(fields at: 'kind') = 'expression'
		ifTrue: [ outcome at: 'value' put: (expression valueWith: (reader valueOf: (fields at: 'data'))) ]
		ifFalse: [ outcome at: 'compiled' put: true ]
]

{ #category : 'private' }
JinjaCase >> runInto: outcome [

	| kind |
	reader := JinjaCaseReader forCase: self.
	kind := fields at: 'kind'.
	(kind endsWith: 'expression') ifTrue: [ ^ self runExpressionInto: outcome ].
	kind = 'render' ifTrue: [ ^ outcome at: 'text' put: (self template render: (reader valueOf: (fields at: 'data'))) ].
	kind = 'parse'
		ifTrue: [ (reader environment parserOn: self source name: nil) parse ]
		ifFalse: [ self template ].
	outcome at: 'compiled' put: true
]

{ #category : 'initialization' }
JinjaCase >> setFields: aDictionary [

	fields := aDictionary
]

{ #category : 'accessing' }
JinjaCase >> source [

	^ fields at: 'source'
]

{ #category : 'running' }
JinjaCase >> template [

	| name |
	name := fields at: 'name'.
	^ ((fields at: 'templates') includesKey: name)
		  ifTrue: [ reader environment templateNamed: name ]
		  ifFalse: [
				  self source
					  ifNil: [ reader environment templateNamed: name ]
					  ifNotNil: [ JinjaTemplate from: self source name: name environment: reader environment ] ]
]

{ #category : 'accessing' }
JinjaCase >> test [

	^ fields at: 'test'
]
