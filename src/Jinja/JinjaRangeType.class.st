"
I am `range`.
"
Class {
	#name : 'JinjaRangeType',
	#superclass : 'JinjaSequenceType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'testing' }
JinjaRangeType >> canFold [

	^ true
]

{ #category : 'accessing' }
JinjaRangeType >> copyOf: aValue at: aRange [

	^ aValue copyAt: aRange
]

{ #category : 'collections' }
JinjaRangeType >> does: aValue contain: anotherValue in: aRun [

	| type number |
	type := anotherValue jinjaType.
	type isNumeric ifFalse: [ ^ false ].
	number := type numberFrom: anotherValue.
	^ (JinjaFloatType instance isWhole: number asFloat in: aRun) and: [ (aValue indexOf: number asInteger) > 0 ]
]

{ #category : 'comparing' }
JinjaRangeType >> is: aValue atMost: anotherValue in: aRun [

	^ JinjaMissing
]

{ #category : 'comparing' }
JinjaRangeType >> is: aValue lessThan: anotherValue in: aRun [

	^ JinjaMissing
]

{ #category : 'operators' }
JinjaRangeType >> multiply: aValue with: anotherValue in: aRun [

	^ JinjaMissing
]

{ #category : 'accessing' }
JinjaRangeType >> name [

	^ 'range'
]

{ #category : 'values' }
JinjaRangeType >> print: aValue on: aStream in: aRun [

	aStream print: aValue
]

{ #category : 'errors' }
JinjaRangeType >> refusalToAdd: aValue [

	^ nil
]

{ #category : 'errors' }
JinjaRangeType >> refusalToMultiplyWith: aValue [

	^ nil
]

{ #category : 'accessing' }
JinjaRangeType >> reverseIteratorNameOf: aValue [

	^ 'range_iterator'
]

{ #category : 'attributes' }
JinjaRangeType >> startOf: aValue [

	<jinjaAttribute: 'start'>
	^ aValue start
]

{ #category : 'attributes' }
JinjaRangeType >> stepOf: aValue [

	<jinjaAttribute: 'step'>
	^ aValue step
]

{ #category : 'attributes' }
JinjaRangeType >> stopOf: aValue [

	<jinjaAttribute: 'stop'>
	^ aValue stop
]
