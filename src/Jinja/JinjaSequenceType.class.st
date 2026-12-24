"
I am what `str`, `list`, `tuple` and `range` have in common: a size, elements by index from both ends, and slices.
"
Class {
	#name : 'JinjaSequenceType',
	#superclass : 'JinjaType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'collections' }
JinjaSequenceType >> at: aKey of: aValue in: aRun [

	| type index size |
	type := aKey jinjaType.
	type isIntegral ifFalse: [ ^ JinjaMissing ].
	index := type numberFrom: aKey.
	size := (self elementsOf: aValue) size.
	index < 0 ifTrue: [ index := index + size ].
	^ (index between: 0 and: size - 1)
		  ifTrue: [ self elementAt: index + 1 of: aValue ]
		  ifFalse: [ JinjaMissing ]
]

{ #category : 'private' }
JinjaSequenceType >> compare: aValue with: anotherValue sizes: aBlock in: aRun [

	| left right index |
	(self isComparableWith: anotherValue jinjaType) ifFalse: [ ^ JinjaMissing ].
	left := self elementsOf: aValue.
	right := self elementsOf: anotherValue.
	index := self firstDifferenceOf: left and: right in: aRun.
	^ index = 0
		  ifTrue: [ aBlock value: left size value: right size ]
		  ifFalse: [ aRun isElement: (left at: index) asJinjaValue before: (right at: index) asJinjaValue ]
]

{ #category : 'accessing' }
JinjaSequenceType >> copyOf: aValue at: aRange [
	"Answer a sequence of the same type with the elements at the indexes, which are from 0."

	self subclassResponsibility
]

{ #category : 'collections' }
JinjaSequenceType >> does: aValue contain: anotherValue in: aRun [

	| elements |
	elements := self elementsOf: aValue.
	1 to: elements size do: [ :index | (aRun is: (elements at: index) sameAs: anotherValue) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'comparing' }
JinjaSequenceType >> does: aValue equal: anotherValue in: aRun [

	| left right |
	(self isComparableWith: anotherValue jinjaType) ifFalse: [ ^ false ].
	left := self elementsOf: aValue.
	right := self elementsOf: anotherValue.
	^ left size = right size and: [ (self firstDifferenceOf: left and: right in: aRun) = 0 ]
]

{ #category : 'accessing' }
JinjaSequenceType >> elementAt: anIndex of: aValue [

	^ (aValue at: anIndex) asJinjaValue
]

{ #category : 'accessing' }
JinjaSequenceType >> elementsOf: aValue [
	"Answer something that knows `at:` and `size`."

	^ aValue
]

{ #category : 'private' }
JinjaSequenceType >> failIndexOf: anElement in: aRun [

	JinjaValueError signal: ('{1} is not in {2}' format: {
				 (aRun printOf: anElement).
				 self name })
]

{ #category : 'comparing' }
JinjaSequenceType >> firstDifferenceOf: aSequence and: anotherSequence in: aRun [
	"Answer the index, from 1, of the first elements that are not equal, or 0."

	^ aRun nest: [
			  (1 to: (aSequence size min: anotherSequence size))
				  detect: [ :index |
						  aRun tick.
						  (aRun is: (aSequence at: index) sameAs: (anotherSequence at: index)) not ]
				  ifNone: [ 0 ] ]
]

{ #category : 'methods of Python' }
JinjaSequenceType >> in: aValue occurrencesOf: anElement run: aRun [

	<jinjaMethod: 'count' arguments: #( value #/ )>
	| count |
	count := 0.
	(self elementsOf: aValue) do: [ :each |
			aRun tick.
			(aRun is: each sameAs: anElement) ifTrue: [ count := count + 1 ] ].
	^ count
]

{ #category : 'private' }
JinjaSequenceType >> indexBound: aValue [
	"Answer where a search begins or ends. For a slice, None is possible too."

	aValue ifNil: [ JinjaTypeError signal: 'slice indices must be integers or have an __index__ method' ].
	^ self sliceBound: aValue
]

{ #category : 'methods' }
JinjaSequenceType >> indexIn: aValue of: anElement from: start to: stop run: aRun [

	<jinjaMethod: 'index' arguments: #( value #( start 0 ) #( stop JinjaMissing ) #/ )>
	| elements range |
	elements := self elementsOf: aValue.
	range := JinjaRange
		         of: elements size
		         from: (self indexBound: start)
		         to: (stop == #JinjaMissing ifFalse: [ self indexBound: stop ])
		         by: 1.
	range do: [ :index |
			aRun tick.
			(aRun is: (elements at: index + 1) sameAs: anElement) ifTrue: [ ^ index ] ].
	self failIndexOf: anElement in: aRun
]

{ #category : 'comparing' }
JinjaSequenceType >> indexOf: aValue in: aSequence run: aRun [
	"Answer the index of the element, from 1, or 0."

	| elements |
	elements := self elementsOf: aSequence.
	1 to: elements size do: [ :index | (aRun is: (elements at: index) sameAs: aValue) ifTrue: [ ^ index ] ].
	^ 0
]

{ #category : 'comparing' }
JinjaSequenceType >> is: aValue atMost: anotherValue in: aRun [

	^ self
		  compare: aValue
		  with: anotherValue
		  sizes: [ :size :anotherSize | size <= anotherSize ]
		  in: aRun
]

{ #category : 'comparing' }
JinjaSequenceType >> is: aValue lessThan: anotherValue in: aRun [

	^ self
		  compare: aValue
		  with: anotherValue
		  sizes: [ :size :anotherSize | size < anotherSize ]
		  in: aRun
]

{ #category : 'testing' }
JinjaSequenceType >> isComparableWith: aType [
	"Answer whether Python compares my values with those of the type element by element."

	^ aType == self
]

{ #category : 'testing' }
JinjaSequenceType >> isIndexed: aValue [

	^ true
]

{ #category : 'testing' }
JinjaSequenceType >> isIterable: aValue [

	^ true
]

{ #category : 'testing' }
JinjaSequenceType >> isSized: aValue [

	^ true
]

{ #category : 'values' }
JinjaSequenceType >> isTrue: aValue in: aRun [

	^ (self elementsOf: aValue) isNotEmpty
]

{ #category : 'collections' }
JinjaSequenceType >> iteratorOf: aValue in: aRun [

	^ JinjaSequenceIterator on: (self elementsOf: aValue)
]

{ #category : 'operators' }
JinjaSequenceType >> multiply: aValue with: anotherValue in: aRun [

	| type count size |
	type := anotherValue jinjaType.
	type isIntegral ifFalse: [ ^ JinjaMissing ].
	count := self repetitionsFrom: (type numberFrom: anotherValue).
	size := (self elementsOf: aValue) size.
	aRun checkSize: size * count.
	^ self repeat: aValue times: (size = 0
			   ifTrue: [ 0 ]
			   ifFalse: [ count ])
]

{ #category : 'private' }
JinjaSequenceType >> printElementsOf: aValue on: aStream in: aRun [
	"The program may have given a collection that is too large to be copied."

	aRun print: aValue size elementsOn: aStream using: [ :index | aRun print: (self elementAt: index of: aValue) on: aStream ]
]

{ #category : 'operators' }
JinjaSequenceType >> reflectedMultiply: aValue with: anotherValue in: aRun [

	^ self multiply: aValue with: anotherValue in: aRun
]

{ #category : 'errors' }
JinjaSequenceType >> refusalToAdd: aValue [

	^ 'can only concatenate {1} (not "{2}") to {1}' format: {
			  self name.
			  (aValue jinjaType nameOf: aValue) }
]

{ #category : 'errors' }
JinjaSequenceType >> refusalToMultiplyWith: aValue [

	^ 'can''t multiply sequence by non-int of type {1}' format: { (JinjaText quote: (aValue jinjaType nameOf: aValue)) }
]

{ #category : 'operators' }
JinjaSequenceType >> repeat: aValue times: anInteger [

	self subclassResponsibility
]

{ #category : 'operators' }
JinjaSequenceType >> repetitionsFrom: anInteger [
	"Answer how often to repeat a value. Python refuses a number of more than 64 bits, for an empty value too."

	(anInteger between: (2 raisedTo: 63) negated and: (2 raisedTo: 63) - 1) ifFalse: [
		JinjaOverflowError signal: 'cannot fit ''int'' into an index-sized integer' ].
	^ anInteger max: 0
]

{ #category : 'accessing' }
JinjaSequenceType >> reversedElementsOf: aValue in: aRun [

	| size |
	size := (self elementsOf: aValue) size.
	aRun checkSize: size.
	^ (size to: 1 by: -1) collect: [ :each | self elementAt: each of: aValue ]
]

{ #category : 'collections' }
JinjaSequenceType >> sizeOf: aValue in: aRun [

	^ (self elementsOf: aValue) size
]

{ #category : 'collections' }
JinjaSequenceType >> slice: aValue from: start to: stop by: step in: aRun [
	"Python looks at the step first."

	| increment range |
	increment := self sliceBound: step.
	increment = 0 ifTrue: [ JinjaValueError signal: 'slice step cannot be zero' ].
	range := JinjaRange
		         of: (self elementsOf: aValue) size
		         from: (self sliceBound: start)
		         to: (self sliceBound: stop)
		         by: increment.
	aRun checkSize: range size.
	^ self copyOf: aValue at: range
]

{ #category : 'private' }
JinjaSequenceType >> sliceBound: aValue [

	| type |
	aValue ifNil: [ ^ nil ].
	type := aValue jinjaType.
	type isIntegral ifFalse: [ JinjaTypeError signal: 'slice indices must be integers or None or have an __index__ method' ].
	^ type numberFrom: aValue
]
