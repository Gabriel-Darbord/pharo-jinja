"
I write numbers for JinjaPercentField and JinjaFormatSpec: with a sign, a prefix, groups of digits, and zeros in front.

```smalltalk
JinjaNumberFormat new
	grouping: $,;
	precision: 2;
	type: $f;
	textOf: 1234.5 width: 0. ""'1,234.50'""
```
"
Class {
	#name : 'JinjaNumberFormat',
	#superclass : 'Object',
	#instVars : [
		'sign',
		'isAlternate',
		'grouping',
		'precision',
		'type',
		'isPositiveZero'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'private' }
JinjaNumberFormat >> base [

	type = $b ifTrue: [ ^ 2 ].
	type = $o ifTrue: [ ^ 8 ].
	^ (type = $x or: [ type = $X ])
		  ifTrue: [ 16 ]
		  ifFalse: [ 10 ]
]

{ #category : 'private' }
JinjaNumberFormat >> fixedDigitsOf: aFloat [

	| size text |
	size := precision ifNil: [ 6 ].
	text := JinjaFloats fixed: aFloat digits: (size min: 1100).
	aFloat isInfinite | aFloat isNaN ifTrue: [ ^ text ].
	(isAlternate and: [ size = 0 ]) ifTrue: [ ^ text , '.' ].
	^ text , (String new: (size - 1100 max: 0) withAll: $0)
]

{ #category : 'private' }
JinjaNumberFormat >> floatDigitsOf: aFloat [
	"The text of a float has no more digits than about 1100, so that the others are zeros."

	| size text zeros |
	type = $% ifTrue: [ ^ (self fixedDigitsOf: (aFloat * 100.0) abs) , '%' ].
	'fF' indexOf: (type ifNil: [ $r ]) ifAbsent: [
			size := precision ifNil: [ 6 ].
			zeros := size - 1100 max: 0.
			text := self shortTextOf: aFloat abs digits: size - zeros.
			^ (type isNotNil and: [ type isUppercase ])
				  ifTrue: [ text asUppercase ]
				  ifFalse: [ text ] ].
	^ type = $F
		  ifTrue: [ (self fixedDigitsOf: aFloat abs) asUppercase ]
		  ifFalse: [ self fixedDigitsOf: aFloat abs ]
]

{ #category : 'private' }
JinjaNumberFormat >> group: aString width: anInteger [
	"Put a mark between the groups of the digits before the point, and zeros in front."

	| size digits rest grouped |
	grouping ifNil: [ ^ aString padLeftTo: anInteger with: $0 ].
	size := aString findFirst: [ :each | (each isDigit or: [ self base = 16 and: [ each isLetter ] ]) not ].
	size := size = 0
		        ifTrue: [ aString size ]
		        ifFalse: [ size - 1 ].
	digits := aString first: size.
	rest := aString allButFirst: size.
	grouped := self groupsOf: digits.
	[ digits isNotEmpty and: [ grouped size + rest size < anInteger ] ] whileTrue: [
			digits := digits padLeftTo: digits size + ((anInteger - grouped size - rest size) * 3 // 4 max: 1) with: $0.
			grouped := self groupsOf: digits ].
	^ grouped , rest
]

{ #category : 'accessing' }
JinjaNumberFormat >> grouping: aCharacterOrNil [

	grouping := aCharacterOrNil
]

{ #category : 'private' }
JinjaNumberFormat >> groupsOf: digits [

	| size |
	size := self base = 10
		        ifTrue: [ 3 ]
		        ifFalse: [ 4 ].
	^ String streamContents: [ :stream |
			  digits withIndexDo: [ :each :index |
					  (index > 1 and: [ digits size - index + 1 \\ size = 0 ]) ifTrue: [ stream nextPut: grouping ].
					  stream nextPut: each ] ]
]

{ #category : 'initialization' }
JinjaNumberFormat >> initialize [

	super initialize.
	sign := $-.
	isAlternate := isPositiveZero := false.
	type := $d
]

{ #category : 'private' }
JinjaNumberFormat >> integerDigitsOf: anInteger [

	| digits |
	digits := anInteger printStringBase: self base.
	type = $x ifTrue: [ digits := digits asLowercase ].
	^ digits padLeftTo: (precision ifNil: [ 0 ]) with: $0
]

{ #category : 'accessing' }
JinjaNumberFormat >> isAlternate: aBoolean [

	isAlternate := aBoolean
]

{ #category : 'accessing' }
JinjaNumberFormat >> isPositiveZero: aBoolean [
	"Whether a zero never has a minus."

	isPositiveZero := aBoolean
]

{ #category : 'formatting' }
JinjaNumberFormat >> partsOf: aNumber width: anInteger [
	"Answer the sign with the prefix, and the digits. Both together have at least the width."

	| digits prefix |
	digits := aNumber isFloat
		          ifTrue: [ self floatDigitsOf: aNumber ]
		          ifFalse: [ self integerDigitsOf: aNumber abs ].
	prefix := (self signOf: aNumber digits: digits) , self prefix.
	^ {
		  prefix.
		  (self group: digits width: anInteger - prefix size) }
]

{ #category : 'accessing' }
JinjaNumberFormat >> precision: anIntegerOrNil [

	precision := anIntegerOrNil
]

{ #category : 'private' }
JinjaNumberFormat >> prefix [

	^ (isAlternate and: [ self base ~= 10 ])
		  ifTrue: [ '0' , type asString ]
		  ifFalse: [ '' ]
]

{ #category : 'private' }
JinjaNumberFormat >> shortTextOf: aFloat digits: anInteger [

	| text |
	text := self textOf: aFloat digits: anInteger.
	^ (isAlternate and: [ (text includes: $.) not and: [ aFloat isInfinite not and: [ aFloat isNaN not ] ] ])
		  ifTrue: [
				  String streamContents: [ :stream |
					  stream << (text copyUpTo: $e) << '.' << (text copyFrom: (text copyUpTo: $e) size + 1 to: text size) ] ]
		  ifFalse: [ text ]
]

{ #category : 'accessing' }
JinjaNumberFormat >> sign: aCharacter [
	"With $+ or a space, a number that is not negative has this sign."

	sign := aCharacter
]

{ #category : 'private' }
JinjaNumberFormat >> signOf: aNumber digits: aString [

	((JinjaFloats isNegative: aNumber) and: [
		 isPositiveZero not or: [ aNumber isInfinite or: [ aString anySatisfy: [ :each | each between: $1 and: $9 ] ] ] ]) ifTrue: [
		^ '-' ].
	^ sign = $-
		  ifTrue: [ '' ]
		  ifFalse: [ sign asString ]
]

{ #category : 'private' }
JinjaNumberFormat >> textOf: aFloat digits: anInteger [

	type ifNil: [
		^ precision
			  ifNil: [ JinjaFloats print: aFloat ]
			  ifNotNil: [ JinjaFloats short: aFloat digits: anInteger keepZeros: isAlternate ] ].
	^ type asLowercase = $e
		  ifTrue: [ JinjaFloats exponential: aFloat digits: anInteger ]
		  ifFalse: [ JinjaFloats general: aFloat digits: anInteger keepZeros: isAlternate ]
]

{ #category : 'formatting' }
JinjaNumberFormat >> textOf: aNumber width: anInteger [
	"Answer the number with zeros in front, up to the width."

	| parts |
	parts := self partsOf: aNumber width: anInteger.
	^ parts first , parts second
]

{ #category : 'accessing' }
JinjaNumberFormat >> type: aCharacterOrNil [

	type := aCharacterOrNil
]
