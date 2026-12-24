"
I am `dict`. A template can change the dictionaries that it makes itself, and only read those that the program gives it.

A `Dictionary` of Pharo has no order of its own. Pass an `OrderedDictionary` when the order of the keys matters.
"
Class {
	#name : 'JinjaMappingType',
	#superclass : 'JinjaType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'collections' }
JinjaMappingType >> at: aKey of: aValue in: aRun [
	"Jinja does not mind a key that can not be one."

	aKey jinjaType isText ifTrue: [ ^ self in: aValue at: aKey ifAbsent: [ JinjaMissing ] ].
	^ [ self in: aValue at: aKey ifAbsent: [ JinjaMissing ] ]
		  on: JinjaTypeError
		  do: [ JinjaMissing ]
]

{ #category : 'testing' }
JinjaMappingType >> canRepeat: aValue in: aRun [

	aValue keysAndValuesDo: [ :key :value |
			aRun tick.
			((key asJinjaValue jinjaType canFold: key asJinjaValue in: aRun) and: [
				 value asJinjaValue jinjaType canRepeat: value asJinjaValue in: aRun ]) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'methods' }
JinjaMappingType >> clear: aDictionary in: aRun [

	<jinjaMutator: 'clear' arguments: #(  )>
	aDictionary removeAll.
	^ nil
]

{ #category : 'methods' }
JinjaMappingType >> copyOf: aValue in: aRun [

	<jinjaMethod: 'copy' arguments: #(  )>
	| copy |
	copy := JinjaDict new.
	aValue keysAndValuesDo: [ :key :value | copy at: key asJinjaValue put: value ].
	^ copy
]

{ #category : 'methods' }
JinjaMappingType >> dictionary: aValue fromKeys: keys value: anotherValue in: aRun [

	<jinjaMethod: 'fromkeys' arguments: #( iterable #( value nil ) #/ )>
	| copy |
	copy := JinjaDict new.
	(aRun arrayFrom: keys) do: [ :each |
			aRun tick.
			copy at: each put: anotherValue ].
	^ copy
]

{ #category : 'collections' }
JinjaMappingType >> does: aValue contain: anotherValue in: aRun [

	self in: aValue at: anotherValue ifAbsent: [ ^ false ].
	^ true
]

{ #category : 'comparing' }
JinjaMappingType >> does: aValue equal: anotherValue in: aRun [

	^ anotherValue jinjaType isMapping and: [
			  aValue size = anotherValue size and: [
					  aRun nest: [
							  aValue keys allSatisfy: [ :key |
									  self
										  is: key
										  of: aValue
										  sameIn: anotherValue
										  run: aRun ] ] ] ]
]

{ #category : 'accessing' }
JinjaMappingType >> in: aDictionary at: aKey ifAbsent: aBlock [
	"Answer the value. The program may have written the key as a symbol, or as a boolean, where Python sees the string or the number that is equal to it."

	| key |
	key := aKey jinjaType keyOf: aKey.
	^ (aDictionary
		   at: aKey
		   ifAbsent: [ aDictionary at: key ifAbsent: [ aDictionary at: (self otherKeyFor: key) ifAbsent: [ ^ aBlock value ] ] ])
		  asJinjaValue
]

{ #category : 'comparing' }
JinjaMappingType >> is: aKey of: aDictionary sameIn: anotherDictionary run: aRun [

	| other |
	other := anotherDictionary jinjaType in: anotherDictionary at: aKey asJinjaValue ifAbsent: [ ^ false ].
	^ aRun is: (aDictionary at: aKey) sameAs: other
]

{ #category : 'testing' }
JinjaMappingType >> isIndexed: aValue [

	^ true
]

{ #category : 'testing' }
JinjaMappingType >> isIterable: aValue [

	^ true
]

{ #category : 'testing' }
JinjaMappingType >> isMapping [

	^ true
]

{ #category : 'testing' }
JinjaMappingType >> isSized: aValue [

	^ true
]

{ #category : 'values' }
JinjaMappingType >> isTrue: aValue in: aRun [

	^ aValue isNotEmpty
]

{ #category : 'methods' }
JinjaMappingType >> itemsOf: aValue in: aRun [

	<jinjaMethod: 'items' arguments: #(  )>
	^ JinjaItemsView on: aValue
]

{ #category : 'collections' }
JinjaMappingType >> iteratorOf: aValue in: aRun [

	| keys size position |
	keys := aValue keys asArray.
	size := keys size.
	position := 0.
	^ JinjaGenerator on: [
			  aValue size = size ifFalse: [ JinjaRuntimeError signal: 'dictionary changed size during iteration' ].
			  position := position + 1.
			  position > size
				  ifTrue: [ JinjaMissing ]
				  ifFalse: [ (keys at: position) asJinjaValue ] ]
]

{ #category : 'values' }
JinjaMappingType >> keyOf: aValue [

	self failUnhashable: aValue
]

{ #category : 'methods' }
JinjaMappingType >> keysOf: aValue in: aRun [

	<jinjaMethod: 'keys' arguments: #(  )>
	^ JinjaKeysView on: aValue
]

{ #category : 'accessing' }
JinjaMappingType >> name [

	^ 'dict'
]

{ #category : 'methods' }
JinjaMappingType >> of: aDictionary at: aKey setDefault: aValue in: aRun [

	<jinjaMutator: 'setdefault' arguments: #( key #( default nil ) #/ )>
	^ aDictionary at: aKey ifAbsent: [
			  aDictionary at: aKey put: aValue.
			  aValue ]
]

{ #category : 'methods' }
JinjaMappingType >> of: aValue get: aKey default: anotherValue in: aRun [

	<jinjaMethod: 'get' arguments: #( key #( default nil ) #/ )>
	^ self in: aValue at: aKey ifAbsent: [ anotherValue ]
]

{ #category : 'methods' }
JinjaMappingType >> of: aDictionary pop: aKey default: aValue in: aRun [
	"Python does not look for the key in an empty dictionary, so there any value can be asked for."

	<jinjaMutator: 'pop' arguments: #( key #( default JinjaMissing ) #/ )>
	| missing |
	missing := [
		           aValue == #JinjaMissing ifTrue: [ JinjaKeyError signal: (aRun printOf: aKey) ].
		           aValue ].
	aDictionary isEmpty ifTrue: [ ^ missing value ].
	^ aDictionary removeKey: aKey ifAbsent: missing
]

{ #category : 'private' }
JinjaMappingType >> otherKeyFor: aKey [

	aKey = 1 ifTrue: [ ^ true ].
	aKey = 0 ifTrue: [ ^ false ].
	aKey isString ifFalse: [ ^ aKey ].
	^ (Symbol findInterned: aKey) ifNil: [ aKey ]
]

{ #category : 'methods' }
JinjaMappingType >> popItemOf: aDictionary in: aRun [

	<jinjaMutator: 'popitem' arguments: #(  )>
	| last |
	aDictionary isEmpty ifTrue: [ JinjaKeyError signal: (JinjaText quote: 'popitem(): dictionary is empty') ].
	last := aDictionary associations last.
	aDictionary removeKey: last key ifAbsent: [ ].
	^ JinjaTuple with: last key with: last value
]

{ #category : 'values' }
JinjaMappingType >> print: aValue on: aStream in: aRun [

	aRun
		printing: aValue
		on: aStream
		recursive: '{...}'
		do: [
				| keys |
				aStream nextPut: ${.
				keys := aValue keys.
				aRun printAll: keys on: aStream using: [ :key |
						aRun print: key asJinjaValue on: aStream.
						aStream nextPutAll: ': '.
						aRun print: (aValue at: key) asJinjaValue on: aStream ].
				aStream nextPut: $} ]
]

{ #category : 'accessing' }
JinjaMappingType >> reverseIteratorNameOf: aValue [

	^ 'dict_reversekeyiterator'
]

{ #category : 'accessing' }
JinjaMappingType >> reversedElementsOf: aValue in: aRun [

	^ aValue keys asArray reversed collect: [ :each | each asJinjaValue ]
]

{ #category : 'collections' }
JinjaMappingType >> sizeOf: aValue in: aRun [

	^ aValue size
]

{ #category : 'collections' }
JinjaMappingType >> slice: aValue from: start to: stop by: step in: aRun [
	"Python looks for a key that is the slice."

	{
		start.
		stop.
		step } do: [ :each | each jinjaType keyOf: each ].
	JinjaKeyError signal: (aRun printOf: (JinjaSlice from: start to: stop by: step))
]

{ #category : 'methods' }
JinjaMappingType >> update: aDictionary from: arguments with: keywords in: aRun [

	<jinjaMutator: 'update' arguments: #( '*args' '**kwargs' )>
	arguments size > 1 ifTrue: [ JinjaTypeError signal: ('update expected at most 1 argument, got {1}' format: { arguments size }) ].
	arguments do: [ :each | aRun addTo: aDictionary from: each ].
	aRun addTo: aDictionary from: keywords.
	^ nil
]

{ #category : 'methods' }
JinjaMappingType >> valuesOf: aValue in: aRun [

	<jinjaMethod: 'values' arguments: #(  )>
	^ JinjaValuesView on: aValue
]
