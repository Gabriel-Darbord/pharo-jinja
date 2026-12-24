"
I find entries whose keys have the same hash in Pharo. I compute another hash, which depends on a random number: I write the key as a row of small numbers, and take them as the digits of one number. This is slower than the hash of Pharo, but no template can choose keys that have the same one.

Two different keys never give the same row, because each part begins with its kind and its size.

```smalltalk
| table |
table := JinjaCrowdedKeyTable new.
(table hashOf: 1) = (table hashOf: 1.0) ""true""
```
"
Class {
	#name : 'JinjaCrowdedKeyTable',
	#superclass : 'JinjaKeyTable',
	#instVars : [
		'total'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaCrowdedKeyTable class >> withAll: entries [
	"The entries leave the place where they were."

	| table |
	table := self new.
	entries do: [ :each |
			each next: nil.
			table add: each ].
	^ table
]

{ #category : 'private' }
JinjaCrowdedKeyTable >> addDigit: anInteger [

	total := total * Base + anInteger \\ self class prime
]

{ #category : 'private' }
JinjaCrowdedKeyTable >> addFloat: aFloat [

	aFloat isNaN ifTrue: [
			self addDigit: 6.
			^ self addDigit: aFloat identityHash ].
	(aFloat isFinite and: [ aFloat fractionPart = 0.0 ]) ifTrue: [ ^ self addInteger: aFloat truncated ].
	self addDigit: 7.
	1 to: 2 do: [ :index |
			self addDigit: (aFloat basicAt: index) >> 16.
			self addDigit: ((aFloat basicAt: index) bitAnd: 16rFFFF) ]
]

{ #category : 'private' }
JinjaCrowdedKeyTable >> addInteger: anInteger [

	self addDigit: (anInteger < 0
			 ifTrue: [ 3 ]
			 ifFalse: [ 4 ]).
	self addDigit: anInteger bytesCount.
	1 to: anInteger bytesCount do: [ :index | self addDigit: (anInteger byteAt: index) ]
]

{ #category : 'private' }
JinjaCrowdedKeyTable >> addKey: aKey [
	"Equal keys must give the same digits, also when one is an integer and the other one a float."

	aKey isString ifTrue: [ ^ self addString: aKey ].
	aKey isInteger ifTrue: [ ^ self addInteger: aKey ].
	aKey isNumber ifTrue: [ ^ self addFloat: aKey asFloat ].
	aKey isArray ifTrue: [ ^ self addTuple: aKey ].
	self addDigit: 1.
	self addDigit: (aKey hash bitAnd: 16rFFFFFF)
]

{ #category : 'private' }
JinjaCrowdedKeyTable >> addString: aString [

	self addDigit: 2.
	self addDigit: aString size.
	aString do: [ :each | self addDigit: each asInteger ]
]

{ #category : 'private' }
JinjaCrowdedKeyTable >> addTuple: anArray [

	self addDigit: 5.
	self addDigit: anArray size.
	anArray do: [ :each | self addKey: each ]
]

{ #category : 'private' }
JinjaCrowdedKeyTable >> hashOf: aKey [

	total := 1.
	self addKey: aKey.
	^ total
]

{ #category : 'private' }
JinjaCrowdedKeyTable >> isCrowdedBy: anEntry [
	"No other hash would tell these entries apart."

	^ false
]
