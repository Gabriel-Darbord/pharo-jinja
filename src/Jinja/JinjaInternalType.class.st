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

{ #category : 'collections' }
JinjaInternalType >> at: aKey of: aValue in: aRun [

	^ aValue itemAt: aKey in: aRun
]

{ #category : 'members' }
JinjaInternalType >> attribute: aString of: aValue in: aRun [

	| found |
	found := aValue attribute: aString in: aRun.
	^ found == JinjaMissing
		  ifTrue: [ self hiddenAttribute: aString of: aValue in: aRun ]
		  ifFalse: [ found ]
]

{ #category : 'members' }
JinjaInternalType >> call: aValue with: arguments keywords: keywords in: aFrame [

	^ aValue call: arguments keywords: keywords in: aFrame
]

{ #category : 'members' }
JinjaInternalType >> callMethod: aString of: aValue with: arguments keywords: keywords in: aFrame [
	"What a value of the library has under a name can be a macro or anything else."

	^ JinjaMissing
]

{ #category : 'accessing' }
JinjaInternalType >> describe: aValue [

	^ aValue pythonModule , (super describe: aValue)
]

{ #category : 'collections' }
JinjaInternalType >> does: aValue contain: anotherValue in: aRun [

	^ aValue includes: anotherValue in: aRun
]

{ #category : 'comparing' }
JinjaInternalType >> does: aValue equal: anotherValue in: aRun [

	^ aValue equals: anotherValue in: aRun
]

{ #category : 'values' }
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

{ #category : 'values' }
JinjaInternalType >> isTrue: aValue in: aRun [

	^ aValue isTrueIn: aRun
]

{ #category : 'collections' }
JinjaInternalType >> iteratorOf: aValue in: aRun [

	^ aValue iteratorIn: aRun
]

{ #category : 'accessing' }
JinjaInternalType >> nameOf: aValue [

	^ aValue pythonName
]

{ #category : 'values' }
JinjaInternalType >> print: aValue on: aStream in: aRun [

	aValue printTemplateOn: aStream in: aRun
]

{ #category : 'printing' }
JinjaInternalType >> printMethod: aMember of: aValue on: aStream in: aRun [

	self
		printPythonMethod: aMember
		of: aValue
		on: aStream
		in: aRun
]

{ #category : 'accessing' }
JinjaInternalType >> reverseIteratorNameOf: aValue [

	^ aValue reverseIteratorName
]

{ #category : 'accessing' }
JinjaInternalType >> reversedElementsOf: aValue in: aRun [

	^ aValue reversedElementsIn: aRun
]

{ #category : 'collections' }
JinjaInternalType >> sizeOf: aValue in: aRun [

	^ aValue sizeIn: aRun
]

{ #category : 'values' }
JinjaInternalType >> textOf: aValue in: aRun [

	^ aValue textIn: aRun
]
