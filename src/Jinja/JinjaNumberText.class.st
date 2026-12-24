"
I read numbers from strings as `int` and `float` of Python do, with spaces around, with underscores between digits, and with the digits of all alphabets. I answer nil for a string that is no number.

```smalltalk
JinjaNumberText integerIn: ' 1_000 ' base: 10. ""1000""
JinjaNumberText integerIn: '0xff' base: 16. ""255""
JinjaNumberText floatIn: '1e3'. ""1000.0""
JinjaNumberText floatIn: 'one'. ""nil""
```
"
Class {
	#name : 'JinjaNumberText',
	#superclass : 'Object',
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'private' }
JinjaNumberText class >> baseOf: aString given: anInteger [

	anInteger = 0 ifFalse: [ ^ anInteger ].
	^ #( 16 8 2 )
		  detect: [ :each | (self prefixesOf: each) anySatisfy: [ :prefix | aString asLowercase beginsWith: prefix ] ]
		  ifNone: [ 10 ]
]

{ #category : 'private' }
JinjaNumberText class >> decimalIn: aString [

	| parts mantissa exponent fraction |
	parts := aString splitOn: $e.
	parts size > 2 ifTrue: [ ^ nil ].
	mantissa := parts first splitOn: $..
	mantissa size > 2 ifTrue: [ ^ nil ].
	fraction := mantissa size = 2
		            ifTrue: [ mantissa second ]
		            ifFalse: [ '' ].
	(mantissa first isEmpty and: [ fraction isEmpty ]) ifTrue: [ ^ nil ].
	({
		 mantissa first.
		 fraction } allSatisfy: [ :each | each isEmpty or: [ self isDecimal: each ] ]) ifFalse: [ ^ nil ].
	parts size = 2 ifTrue: [
			exponent := parts second.
			(exponent isNotEmpty and: [ '+-' includes: exponent first ]) ifTrue: [ exponent := exponent allButFirst ].
			(self isDecimal: exponent) ifFalse: [ ^ nil ] ].
	^ JinjaFloats read: (aString copyWithout: $_)
]

{ #category : 'private' }
JinjaNumberText class >> digitsIn: aString base: aBase [
	"Answer the number that the digits make, or nil. An underscore may be between two digits."

	| digits |
	(self isGrouped: aString) ifFalse: [ ^ nil ].
	digits := aString copyWithout: $_.
	(digits allSatisfy: [ :each | each asInteger < 128 and: [ each digitValue between: 0 and: aBase - 1 ] ]) ifFalse: [ ^ nil ].
	(digits size > 4300 and: [ aBase isPowerOfTwo not ]) ifTrue: [
			JinjaValueError signal:
				('Exceeds the limit (4300 digits) for integer string conversion: value has {1} digits' format: { digits size }) ].
	digits size > 100000 ifTrue: [ JinjaLimitError signal: 'an integer has more than 100000 digits' ].
	^ Integer readFrom: digits asUppercase base: aBase
]

{ #category : 'reading' }
JinjaNumberText class >> floatIn: aString [
	"Answer the float, or nil."

	| text isNegative number |
	text := (self plain: aString) asLowercase.
	isNegative := text beginsWith: '-'.
	(isNegative or: [ text beginsWith: '+' ]) ifTrue: [ text := text allButFirst ].
	number := (#( 'inf' 'infinity' ) includes: text)
		          ifTrue: [ Float infinity ]
		          ifFalse: [
				          text = 'nan'
					          ifTrue: [ Float nan copy ]
					          ifFalse: [ self decimalIn: text ] ].
	number ifNil: [ ^ nil ].
	^ isNegative
		  ifTrue: [ number negated ]
		  ifFalse: [ number ]
]

{ #category : 'reading' }
JinjaNumberText class >> integerIn: aString base: anInteger [
	"Answer the integer, or nil. The base 0 means that the string says it, as in `0x10`."

	| text isNegative base |
	text := self plain: aString.
	isNegative := text beginsWith: '-'.
	(isNegative or: [ text beginsWith: '+' ]) ifTrue: [ text := text allButFirst ].
	base := self baseOf: text given: anInteger.
	(text size > 2 and: [ (self prefixesOf: base) includes: (text first: 2) asLowercase ]) ifTrue: [
			text := text allButFirst: 2.
			text first = $_ ifTrue: [ text := text allButFirst ] ].
	(anInteger = 0 and: [
		 base = 10 and: [ text size > 1 and: [ text first = $0 and: [ (text allSatisfy: [ :each | '0_' includes: each ]) not ] ] ] ])
		ifTrue: [ ^ nil ].
	^ (self digitsIn: text base: base) ifNotNil: [ :number |
			  isNegative
				  ifTrue: [ number negated ]
				  ifFalse: [ number ] ]
]

{ #category : 'private' }
JinjaNumberText class >> isDecimal: aString [

	^ (self isGrouped: aString) and: [ aString allSatisfy: [ :each | each = $_ or: [ each between: $0 and: $9 ] ] ]
]

{ #category : 'private' }
JinjaNumberText class >> isGrouped: aString [
	"Answer whether each underscore is between two other characters."

	^ (aString isEmpty or: [ aString first = $_ or: [ aString last = $_ or: [ aString includesSubstring: '__' ] ] ]) not
]

{ #category : 'private' }
JinjaNumberText class >> plain: aString [
	"Answer the string without spaces around, and with the digits of ASCII."

	^ (JinjaText strip: aString) collect: [ :each |
			  (each asInteger > 127 and: [ JinjaUnicode isDecimal: each ])
				  ifTrue: [ Character digitValue: (JinjaUnicode digitOf: each) ]
				  ifFalse: [ each ] ]
]

{ #category : 'private' }
JinjaNumberText class >> prefixesOf: aBase [

	aBase = 16 ifTrue: [ ^ #( '0x' ) ].
	aBase = 8 ifTrue: [ ^ #( '0o' ) ].
	aBase = 2 ifTrue: [ ^ #( '0b' ) ].
	^ #(  )
]
