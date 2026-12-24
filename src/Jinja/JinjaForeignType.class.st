"
I am the type of the objects of the program. A template can print them with their `printString`, and compare them with `=`. It can send them only the messages that the `JinjaPolicy` of the environment allows.
"
Class {
	#name : 'JinjaForeignType',
	#superclass : 'JinjaType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'members' }
JinjaForeignType >> attribute: aString of: aValue in: aRun [

	| value |
	value := aRun environment policy attribute: aString of: aValue.
	^ (value == JinjaMissing and: [ aString beginsWith: '_' ])
		  ifTrue: [ aRun unsafeAttribute: aString of: aValue ]
		  ifFalse: [ value ]
]

{ #category : 'comparing' }
JinjaForeignType >> does: aValue equal: anotherValue in: aRun [

	^ aValue = anotherValue
]

{ #category : 'accessing' }
JinjaForeignType >> nameOf: aValue [

	^ aValue class name
]

{ #category : 'printing' }
JinjaForeignType >> print: aValue on: aStream in: aRun [

	aStream print: aValue
]
