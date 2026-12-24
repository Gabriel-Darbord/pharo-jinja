"
I make of a tuple the array that stands for it as a key of a dictionary.

A tuple can hold the same tuple twice, which holds another one twice, and so on. A short template makes one that needs years to go through. So I count what I go through, and signal an error when it is more than `maximumSize`.

```smalltalk
| one other |
one := JinjaKeyMaker new keyOf: (JinjaTuple with: 1 with: 'a').
other := JinjaKeyMaker new keyOf: (JinjaTuple with: true with: 'a').
one = other ""true""
```
"
Class {
	#name : 'JinjaKeyMaker',
	#superclass : 'Object',
	#instVars : [
		'size'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'accessing' }
JinjaKeyMaker class >> maximumSize [
	"Answer how many elements and characters a key may have, those of the tuples inside of it included. To look for such a key takes a part of a second, and nothing can stop it."

	^ 1000000
]

{ #category : 'private' }
JinjaKeyMaker >> count: anInteger [

	size := size + anInteger.
	size > self class maximumSize ifTrue: [
		JinjaLimitError signal: ('a tuple that is a key has more than {1} characters or elements' format: { self class maximumSize }) ]
]

{ #category : 'initialization' }
JinjaKeyMaker >> initialize [

	super initialize.
	size := 0
]

{ #category : 'converting' }
JinjaKeyMaker >> keyOf: aTuple [
	"Answer an object that is equal to the one of another tuple when both are the same key."

	self count: aTuple size.
	^ aTuple collect: [ :each |
			  | value |
			  value := each asJinjaValue.
			  value jinjaType isTuple
				  ifTrue: [ self keyOf: value ]
				  ifFalse: [ self keyOfElement: value ] ]
]

{ #category : 'private' }
JinjaKeyMaker >> keyOfElement: aValue [

	| key |
	key := aValue jinjaType keyOf: aValue.
	key isString ifTrue: [ self count: key size ].
	key isInteger ifTrue: [ self count: key highBitOfMagnitude // 8 ].
	^ key
]
