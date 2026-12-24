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
	type isNumeric ifFalse: [ "Only a strict undefined value matters: it can not be compared."
		^ aValue isNotEmpty and: [ aRun is: aValue start sameAs: anotherValue ] ].
	number := type numberFrom: anotherValue.
	^ (JinjaFloatType instance isWhole: number asFloat in: aRun) and: [ (aValue indexOf: number asInteger) > 0 ]
]

{ #category : 'private' }
JinjaRangeType >> failIndexOf: anElement in: aRun [
	"Python looks for a number in one way, and for all else as in any sequence."

	anElement jinjaType isIntegral ifTrue: [ ^ super failIndexOf: anElement in: aRun ].
	JinjaValueError signal: 'sequence.index(x): x not in sequence'
]

{ #category : 'methods' }
JinjaRangeType >> indexIn: aValue of: anElement run: aRun [

	<jinjaMethod: 'index' arguments: #( value #/ )>
	(self does: aValue contain: anElement in: aRun) ifFalse: [ self failIndexOf: anElement in: aRun ].
	^ (aValue indexOf: (anElement jinjaType numberFrom: anElement) asInteger) - 1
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
