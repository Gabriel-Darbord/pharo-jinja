"
I am `set`. A template can not write one, but the program can pass one.
"
Class {
	#name : 'JinjaSetType',
	#superclass : 'JinjaType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'printing' }
JinjaSetType >> brackets [

	^ '{}'
]

{ #category : 'methods' }
JinjaSetType >> copyOf: aValue in: aRun [

	<jinjaMethod: 'copy' arguments: #(  )>
	^ aValue copy
]

{ #category : 'methods' }
JinjaSetType >> differenceOf: aValue with: others in: aRun [

	<jinjaMethod: 'difference' arguments: #( '*args' )>
	^ others inject: aValue copy into: [ :found :other |
			  self
				  select: [ :each :keys | (keys includesKey: each) not ]
				  from: found
				  comparedWith: (aRun arrayFrom: other)
				  in: aRun ]
]

{ #category : 'collections' }
JinjaSetType >> does: aValue contain: anotherValue in: aRun [

	^ (self keysOf: aValue in: aRun) includesKey: anotherValue
]

{ #category : 'comparing' }
JinjaSetType >> does: aValue equal: anotherValue in: aRun [

	^ anotherValue jinjaType == self and: [
		  aValue size = anotherValue size and: [ self does: aValue includeAll: anotherValue in: aRun ] ]
]

{ #category : 'comparing' }
JinjaSetType >> does: aValue includeAll: aCollection in: aRun [

	| keys |
	keys := self keysOf: aValue in: aRun.
	^ aCollection allSatisfy: [ :each |
			  aRun tick.
			  keys includesKey: each asJinjaValue ]
]

{ #category : 'methods' }
JinjaSetType >> intersectionOf: aValue with: others in: aRun [

	<jinjaMethod: 'intersection' arguments: #( '*args' )>
	^ others inject: aValue copy into: [ :found :other |
			  self
				  select: [ :each :keys | keys includesKey: each ]
				  from: found
				  comparedWith: (aRun arrayFrom: other)
				  in: aRun ]
]

{ #category : 'comparing' }
JinjaSetType >> is: aValue atMost: anotherValue in: aRun [

	anotherValue jinjaType == self ifFalse: [ ^ JinjaMissing ].
	^ self does: anotherValue includeAll: aValue in: aRun
]

{ #category : 'methods' }
JinjaSetType >> is: aValue disjointFrom: anotherValue in: aRun [
	"Stop at the first common element, as Python does. So an element after it that can not be a key is no error."

	<jinjaMethod: 'isdisjoint' arguments: #( other #/ )>
	| keys |
	keys := self keysOf: aValue in: aRun.
	^ (aRun arrayFrom: anotherValue) noneSatisfy: [ :each |
			  aRun tick.
			  keys includesKey: each asJinjaValue ]
]

{ #category : 'comparing' }
JinjaSetType >> is: aValue lessThan: anotherValue in: aRun [

	anotherValue jinjaType == self ifFalse: [ ^ JinjaMissing ].
	^ aValue size < anotherValue size and: [ self does: anotherValue includeAll: aValue in: aRun ]
]

{ #category : 'methods' }
JinjaSetType >> is: aValue subsetOf: anotherValue in: aRun [

	<jinjaMethod: 'issubset' arguments: #( other #/ )>
	^ self does: (aRun arrayFrom: anotherValue) includeAll: aValue in: aRun
]

{ #category : 'methods' }
JinjaSetType >> is: aValue supersetOf: anotherValue in: aRun [

	<jinjaMethod: 'issuperset' arguments: #( other #/ )>
	^ self does: aValue includeAll: (aRun arrayFrom: anotherValue) in: aRun
]

{ #category : 'testing' }
JinjaSetType >> isIterable: aValue [

	^ true
]

{ #category : 'testing' }
JinjaSetType >> isSized: aValue [

	^ true
]

{ #category : 'values' }
JinjaSetType >> isTrue: aValue in: aRun [

	^ aValue isNotEmpty
]

{ #category : 'collections' }
JinjaSetType >> iteratorOf: aValue in: aRun [

	^ JinjaSequenceIterator on: aValue asArray
]

{ #category : 'values' }
JinjaSetType >> keyOf: aValue [

	self failUnhashable: aValue
]

{ #category : 'private' }
JinjaSetType >> keysOf: aCollection in: aRun [
	"Answer a dictionary with the elements as keys, because it knows which of them Python takes for the same."

	| keys |
	keys := JinjaDict new.
	aCollection do: [ :each |
			aRun tick.
			keys at: each asJinjaValue put: nil ].
	^ keys
]

{ #category : 'accessing' }
JinjaSetType >> name [

	^ 'set'
]

{ #category : 'values' }
JinjaSetType >> print: aValue on: aStream in: aRun [

	aValue ifEmpty: [ ^ aStream nextPutAll: 'set()' ].
	aStream nextPut: ${.
	aRun printAll: aValue asArray on: aStream using: [ :each | aRun print: each asJinjaValue on: aStream ].
	aStream nextPut: $}
]

{ #category : 'private' }
JinjaSetType >> select: aBlock from: aSet comparedWith: aCollection in: aRun [

	| keys found |
	keys := self keysOf: aCollection in: aRun.
	found := JinjaDict new.
	aSet do: [ :each |
			aRun tick.
			(aBlock value: each asJinjaValue value: keys) ifTrue: [ found at: each asJinjaValue put: nil ] ].
	^ JinjaSet keysOf: found
]

{ #category : 'collections' }
JinjaSetType >> sizeOf: aValue in: aRun [

	^ aValue size
]

{ #category : 'operators' }
JinjaSetType >> subtract: aValue with: anotherValue in: aRun [

	anotherValue jinjaType == self ifFalse: [ ^ JinjaMissing ].
	^ self
		  select: [ :each :keys | (keys includesKey: each) not ]
		  from: aValue
		  comparedWith: anotherValue
		  in: aRun
]

{ #category : 'methods' }
JinjaSetType >> symmetricDifferenceOf: aValue with: anotherValue in: aRun [

	<jinjaMethod: 'symmetric_difference' arguments: #( other #/ )>
	| other |
	other := JinjaSet keysOf: (self keysOf: (aRun arrayFrom: anotherValue) in: aRun).
	^ self
		  unionOf: (self differenceOf: aValue with: { other } in: aRun)
		  with: { (self differenceOf: other with: { aValue } in: aRun) }
		  in: aRun
]

{ #category : 'methods' }
JinjaSetType >> unionOf: aValue with: others in: aRun [

	<jinjaMethod: 'union' arguments: #( '*args' )>
	| keys |
	keys := self keysOf: aValue in: aRun.
	others do: [ :other |
			(aRun arrayFrom: other) do: [ :each |
					aRun tick.
					keys at: each put: nil ] ].
	^ JinjaSet keysOf: keys
]
