"
I am the type of what Jinja itself gives to a template. These objects know what a template can do with them, so I pass everything on to the `JinjaObject`.
"
Class {
	#name : 'JinjaInternalType',
	#superclass : 'JinjaType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'accessing' }
JinjaInternalType >> at: aKey of: aValue in: aRun [

	^ aValue itemAt: aKey in: aRun
]

{ #category : 'accessing' }
JinjaInternalType >> attribute: aString of: aValue in: aRun [

	| found |
	found := aValue attribute: aString in: aRun.
	^ found == JinjaMissing
		  ifTrue: [ self hiddenAttribute: aString of: aValue in: aRun ]
		  ifFalse: [ found ]
]

{ #category : 'calling' }
JinjaInternalType >> call: aValue with: arguments keywords: keywords in: aFrame [

	^ aValue call: arguments keywords: keywords in: aFrame
]

{ #category : 'comparing' }
JinjaInternalType >> does: aValue contain: anotherValue in: aRun [

	^ aValue includes: anotherValue in: aRun
]

{ #category : 'comparing' }
JinjaInternalType >> does: aValue equal: anotherValue in: aRun [

	^ aValue equals: anotherValue in: aRun
]

{ #category : 'printing' }
JinjaInternalType >> escapedTextOf: aValue in: aRun [

	^ aValue escapedTextIn: aRun
]

{ #category : 'testing' }
JinjaInternalType >> isCallable: aValue [

	^ aValue isCallable
]

{ #category : 'testing' }
JinjaInternalType >> isIndexed: aValue [

	^ aValue isIndexed
]

{ #category : 'testing' }
JinjaInternalType >> isIterable: aValue [

	^ aValue isIterable
]

{ #category : 'testing' }
JinjaInternalType >> isSafe: aValue [

	^ aValue isSafe
]

{ #category : 'testing' }
JinjaInternalType >> isSized: aValue [

	^ aValue isSized
]

{ #category : 'testing' }
JinjaInternalType >> isTrue: aValue in: aRun [

	^ aValue isTrueIn: aRun
]

{ #category : 'accessing' }
JinjaInternalType >> iteratorOf: aValue in: aRun [

	^ aValue iteratorIn: aRun
]

{ #category : 'accessing' }
JinjaInternalType >> name [

	^ 'object'
]

{ #category : 'accessing' }
JinjaInternalType >> nameOf: aValue [

	^ aValue pythonName
]

{ #category : 'printing' }
JinjaInternalType >> print: aValue on: aStream in: aRun [

	aValue printTemplateOn: aStream in: aRun
]

{ #category : 'accessing' }
JinjaInternalType >> reversedElementsOf: aValue in: aRun [

	^ aValue reversedElementsIn: aRun
]

{ #category : 'accessing' }
JinjaInternalType >> sizeOf: aValue in: aRun [

	^ aValue sizeIn: aRun
]

{ #category : 'printing' }
JinjaInternalType >> textOf: aValue in: aRun [

	^ aValue textIn: aRun
]
