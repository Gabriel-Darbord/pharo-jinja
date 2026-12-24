"
I render templates and compare the text with what Jinja 3.1.6 gives in Python. My environment does not escape, so that the texts are easy to read.
"
Class {
	#name : 'JinjaTestCase',
	#superclass : 'TestCase',
	#instVars : [
		'environment'
	],
	#category : 'Jinja-Tests-Support',
	#package : 'Jinja-Tests',
	#tag : 'Support'
}

{ #category : 'testing' }
JinjaTestCase class >> isAbstract [

	^ self == JinjaTestCase
]

{ #category : 'asserting' }
JinjaTestCase >> assert: aString fails: anErrorClass saying: expected [

	self
		assert: aString
		with: #(  )
		fails: anErrorClass
		saying: expected
]

{ #category : 'asserting' }
JinjaTestCase >> assert: aString renders: expected [

	self assert: aString with: #(  ) renders: expected
]

{ #category : 'asserting' }
JinjaTestCase >> assert: aString with: data fails: anErrorClass saying: expected [

	| error |
	error := self errorOf: aString with: data.
	self assert: error class equals: anErrorClass.
	self assert: error messageText equals: expected.
	^ error
]

{ #category : 'asserting' }
JinjaTestCase >> assert: aString with: data renders: expected [
	"The data are associations from names to values."

	self assert: (self render: aString with: data) equals: expected
]

{ #category : 'asserting' }
JinjaTestCase >> assertExpressions: pairs [
	"Each expression is followed by the text it has in Python."

	self assertExpressions: pairs with: #(  )
]

{ #category : 'asserting' }
JinjaTestCase >> assertExpressions: pairs with: data [

	pairs pairsDo: [ :expression :expected | self assert: '{{ ' , expression , ' }}' with: data renders: expected ]
]

{ #category : 'asserting' }
JinjaTestCase >> assertExpressionsFail: triplets [
	"Each expression is followed by the name of its error in Python and the message."

	triplets do: [ :each |
			| error |
			error := self errorOf: '{{ ' , each first , ' }}' with: #(  ).
			self
				assert: {
						each first.
						(error ifNotNil: [ error pythonName ]).
						(error ifNotNil: [ error messageText ]) }
				equals: each ]
]

{ #category : 'running' }
JinjaTestCase >> errorOf: aString with: data [
	"Answer the error, or nil."

	^ [
		  self render: aString with: data.
		  nil ]
		  on: JinjaError
		  do: [ :error | error ]
]

{ #category : 'running' }
JinjaTestCase >> render: aString with: data [

	^ (environment templateFromString: aString) render: data
]

{ #category : 'running' }
JinjaTestCase >> setUp [

	super setUp.
	environment := JinjaEnvironment new.
	environment autoescape: false
]

{ #category : 'running' }
JinjaTestCase >> useTemplates: associations [
	"The templates can be named by others."

	environment loader: (JinjaDictionaryLoader on: associations asDictionary)
]
