"
I am `tuple`.
"
Class {
	#name : 'JinjaTupleType',
	#superclass : 'JinjaSequenceType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'operators' }
JinjaTupleType >> add: aValue with: anotherValue in: aRun [

	anotherValue jinjaType isTuple ifFalse: [ ^ JinjaMissing ].
	aRun checkSize: aValue size + anotherValue size.
	^ aValue , anotherValue
]

{ #category : 'printing' }
JinjaTupleType >> brackets [

	^ '()'
]

{ #category : 'testing' }
JinjaTupleType >> canFold [

	^ true
]

{ #category : 'printing' }
JinjaTupleType >> closingFor: aValue [

	^ aValue size = 1
		  ifTrue: [ ',)' ]
		  ifFalse: [ ')' ]
]

{ #category : 'accessing' }
JinjaTupleType >> copyOf: aValue at: aRange [

	| tuple |
	tuple := JinjaTuple new: aRange size.
	1 to: aRange size do: [ :each | tuple at: each put: (aValue at: (aRange at: each) + 1) ].
	^ tuple
]

{ #category : 'testing' }
JinjaTupleType >> isComparableWith: aType [

	^ aType isTuple
]

{ #category : 'testing' }
JinjaTupleType >> isJsonArray [

	^ true
]

{ #category : 'testing' }
JinjaTupleType >> isTuple [

	^ true
]

{ #category : 'values' }
JinjaTupleType >> keyOf: aValue [

	^ aValue collect: [ :each | each asJinjaValue jinjaType keyOf: each asJinjaValue ]
]

{ #category : 'accessing' }
JinjaTupleType >> name [

	^ 'tuple'
]

{ #category : 'values' }
JinjaTupleType >> print: aValue on: aStream in: aRun [

	aRun
		printing: aValue
		on: aStream
		recursive: '(...)'
		do: [
				aStream nextPut: $(.
				self printElementsOf: aValue on: aStream in: aRun.
				aValue size = 1 ifTrue: [ aStream nextPut: $, ].
				aStream nextPut: $) ]
]

{ #category : 'operators' }
JinjaTupleType >> repeat: aValue times: anInteger [

	| tuple size |
	size := aValue size.
	tuple := JinjaTuple new: size * anInteger.
	1 to: tuple size do: [ :each | tuple at: each put: (aValue at: each - 1 \\ size + 1) ].
	^ tuple
]
