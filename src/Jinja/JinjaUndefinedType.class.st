"
I am the type of a name or an attribute that does not exist. It can be printed, looped over and tested, and any other use of it is an error. The subclasses of `JinjaUndefined` decide this differently, so I ask the value.
"
Class {
	#name : 'JinjaUndefinedType',
	#superclass : 'JinjaType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'operators' }
JinjaUndefinedType >> add: aValue with: anotherValue in: aRun [

	aValue failIn: aRun
]

{ #category : 'collections' }
JinjaUndefinedType >> at: aKey of: aValue in: aRun [

	^ aValue attribute: aKey in: aRun
]

{ #category : 'members' }
JinjaUndefinedType >> attribute: aString of: aValue in: aRun [

	^ (JinjaText isHidden: aString)
		  ifTrue: [ aRun unsafeAttribute: aString of: aValue ]
		  ifFalse: [ aValue attribute: aString in: aRun ]
]

{ #category : 'members' }
JinjaUndefinedType >> call: aValue with: arguments keywords: keywords in: aFrame [

	aValue failIn: aFrame run
]

{ #category : 'operators' }
JinjaUndefinedType >> divide: aValue with: anotherValue in: aRun [

	aValue failIn: aRun
]

{ #category : 'collections' }
JinjaUndefinedType >> does: aValue contain: anotherValue in: aRun [

	aValue elementsIn: aRun.
	^ false
]

{ #category : 'comparing' }
JinjaUndefinedType >> does: aValue equal: anotherValue in: aRun [

	^ aValue equals: anotherValue in: aRun
]

{ #category : 'values' }
JinjaUndefinedType >> floatFrom: aValue in: aRun [

	aValue failIn: aRun
]

{ #category : 'operators' }
JinjaUndefinedType >> floorDivide: aValue with: anotherValue in: aRun [

	aValue failIn: aRun
]

{ #category : 'values' }
JinjaUndefinedType >> integerFrom: aValue in: aRun [

	aValue failIn: aRun
]

{ #category : 'comparing' }
JinjaUndefinedType >> is: aValue atMost: anotherValue in: aRun [

	aValue failIn: aRun
]

{ #category : 'comparing' }
JinjaUndefinedType >> is: aValue lessThan: anotherValue in: aRun [

	aValue failIn: aRun
]

{ #category : 'testing' }
JinjaUndefinedType >> isCallable: aValue [

	^ true
]

{ #category : 'testing' }
JinjaUndefinedType >> isIndexed: aValue [

	^ true
]

{ #category : 'testing' }
JinjaUndefinedType >> isIterable: aValue [

	^ true
]

{ #category : 'testing' }
JinjaUndefinedType >> isSafe: aValue [

	^ aValue isSafe
]

{ #category : 'testing' }
JinjaUndefinedType >> isSized: aValue [

	^ true
]

{ #category : 'values' }
JinjaUndefinedType >> isTrue: aValue in: aRun [

	^ aValue isTrueIn: aRun
]

{ #category : 'testing' }
JinjaUndefinedType >> isUndefined [

	^ true
]

{ #category : 'collections' }
JinjaUndefinedType >> iteratorOf: aValue in: aRun [

	^ JinjaSequenceIterator on: (aValue elementsIn: aRun)
]

{ #category : 'values' }
JinjaUndefinedType >> keyOf: aValue [

	^ aValue asKey
]

{ #category : 'operators' }
JinjaUndefinedType >> modulo: aValue with: anotherValue in: aRun [

	aValue failIn: aRun
]

{ #category : 'operators' }
JinjaUndefinedType >> multiply: aValue with: anotherValue in: aRun [

	aValue failIn: aRun
]

{ #category : 'accessing' }
JinjaUndefinedType >> name [

	^ 'Undefined'
]

{ #category : 'accessing' }
JinjaUndefinedType >> nameOf: aValue [

	^ aValue typeName
]

{ #category : 'operators' }
JinjaUndefinedType >> negate: aValue in: aRun [

	aValue failIn: aRun
]

{ #category : 'operators' }
JinjaUndefinedType >> plus: aValue in: aRun [

	aValue failIn: aRun
]

{ #category : 'operators' }
JinjaUndefinedType >> power: aValue with: anotherValue in: aRun [

	aValue failIn: aRun
]

{ #category : 'values' }
JinjaUndefinedType >> print: aValue on: aStream in: aRun [

	aStream nextPutAll: 'Undefined'
]

{ #category : 'operators' }
JinjaUndefinedType >> reflected: aValue with: anotherValue in: aRun [

	aValue failIn: aRun
]

{ #category : 'accessing' }
JinjaUndefinedType >> reversedElementsOf: aValue in: aRun [

	^ aValue elementsIn: aRun
]

{ #category : 'collections' }
JinjaUndefinedType >> sizeOf: aValue in: aRun [

	^ (aValue elementsIn: aRun) size
]

{ #category : 'collections' }
JinjaUndefinedType >> slice: aValue from: start to: stop by: step in: aRun [

	^ aValue attribute: start in: aRun
]

{ #category : 'operators' }
JinjaUndefinedType >> subtract: aValue with: anotherValue in: aRun [

	aValue failIn: aRun
]

{ #category : 'values' }
JinjaUndefinedType >> textOf: aValue in: aRun [

	^ aValue textIn: aRun
]
