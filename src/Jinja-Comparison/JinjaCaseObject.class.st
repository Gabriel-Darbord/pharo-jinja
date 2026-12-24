"
I stand for an object that a test of Jinja makes in Python. I have attributes, and can have a text, a function that a call evaluates, and a block that answers my elements.
"
Class {
	#name : 'JinjaCaseObject',
	#superclass : 'JinjaObject',
	#instVars : [
		'attributes',
		'text',
		'function',
		'items'
	],
	#category : 'Jinja-Comparison',
	#package : 'Jinja-Comparison'
}

{ #category : 'template' }
JinjaCaseObject >> attribute: aString in: aRun [

	^ (attributes at: aString ifAbsent: [ ^ super attribute: aString in: aRun ]) asJinjaValue
]

{ #category : 'accessing' }
JinjaCaseObject >> attributes: aDictionary [

	attributes := aDictionary
]

{ #category : 'template' }
JinjaCaseObject >> call: arguments keywords: keywords in: aFrame [

	^ function
		  ifNil: [ super call: arguments keywords: keywords in: aFrame ]
		  ifNotNil: [ function call: arguments keywords: keywords in: aFrame ]
]

{ #category : 'accessing' }
JinjaCaseObject >> function: aFunction [

	function := aFunction
]

{ #category : 'initialization' }
JinjaCaseObject >> initialize [

	super initialize.
	attributes := Dictionary new.
	text := 'object'
]

{ #category : 'testing' }
JinjaCaseObject >> isCallable [

	^ function isNotNil
]

{ #category : 'testing' }
JinjaCaseObject >> isIndexed [

	^ items isNotNil
]

{ #category : 'template' }
JinjaCaseObject >> itemAt: aValue in: aRun [

	^ items ifNil: [ super itemAt: aValue in: aRun ] ifNotNil: [ (items value: aValue) asJinjaValue ]
]

{ #category : 'accessing' }
JinjaCaseObject >> items: aBlock [
	"The block gets a key and answers the element."

	items := aBlock
]

{ #category : 'template' }
JinjaCaseObject >> printTemplateOn: aStream in: aRun [

	aStream nextPutAll: text
]

{ #category : 'accessing' }
JinjaCaseObject >> pythonName [

	^ 'object'
]

{ #category : 'accessing' }
JinjaCaseObject >> text: aString [

	text := aString
]
