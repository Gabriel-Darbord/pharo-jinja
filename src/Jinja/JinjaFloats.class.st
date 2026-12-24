"
I read and write floats as Python does. All my messages are on the class side.

```smalltalk
JinjaFloats print: 1.0e20. ""'1e+20'""
JinjaFloats print: 2.5e-7. ""'2.5e-07'""
JinjaFloats general: 1234567.0 digits: 6. ""'1.23457e+06'""

""2.675 is a little less than it looks.""
JinjaFloats fixed: 2.675 digits: 2. ""'2.67'""
```
"
Class {
	#name : 'JinjaFloats',
	#superclass : 'Object',
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'reading' }
JinjaFloats class >> digits: anInteger scale: aPower [

	| size |
	anInteger = 0 ifTrue: [ ^ 0.0 ].
	size := anInteger printString size + aPower.
	size > 310 ifTrue: [ ^ Float infinity ].
	size < -330 ifTrue: [ ^ 0.0 ].
	^ (anInteger * (10 raisedTo: aPower)) asFloat
]

{ #category : 'arithmetic' }
JinjaFloats class >> divide: anInteger by: anotherInteger [
	"Answer the float that is nearest to the exact result."

	| float |
	anotherInteger = 0 ifTrue: [ JinjaZeroDivisionError signal: 'division by zero' ].
	float := (anInteger / anotherInteger) asFloat.
	float isInfinite ifTrue: [ JinjaOverflowError signal: 'integer division result too large for a float' ].
	^ (float = 0.0 and: [ anInteger = 0 and: [ anotherInteger < 0 ] ])
		  ifTrue: [ -0.0 ]
		  ifFalse: [ float ]
]

{ #category : 'private' }
JinjaFloats class >> evenDigitsOf: aFloat like: digits [
	"Two texts of the same length can be equally near to a float. Pharo takes the larger one, and Python the even one: 769230769230769.25 is printed with .2 at its end. Shorter texts are never equally near. The floats below a power of two are nearer together than those above it, so the even text can belong to another float."

	| nearest |
	(digits size < 15 or: [ digits last digitValue even ]) ifTrue: [ ^ digits ].
	nearest := self scientific: aFloat digits: digits size.
	^ (nearest key asInteger + 1 = digits asInteger and: [
		   (self digits: nearest key asInteger scale: nearest value - digits size + 1) = aFloat ])
		  ifTrue: [ nearest key ]
		  ifFalse: [ digits ]
]

{ #category : 'formatting' }
JinjaFloats class >> exact: aNumber [

	^ aNumber isFloat
		  ifTrue: [ aNumber asTrueFraction ]
		  ifFalse: [ aNumber ]
]

{ #category : 'values' }
JinjaFloats class >> exponentIn: aString [
	"Answer the exponent, or one of 20 digits where there are more: the number is zero or infinite then as well."

	| isNegative digits exponent |
	isNegative := aString beginsWith: '-'.
	digits := aString trimLeft: [ :each | '-0' includes: each ].
	digits ifEmpty: [ ^ 0 ].
	exponent := (digits first: (digits size min: 20)) asInteger.
	^ isNegative
		  ifTrue: [ exponent negated ]
		  ifFalse: [ exponent ]
]

{ #category : 'formatting' }
JinjaFloats class >> exponential: aNumber digits: aSize [
	"Answer the number as '%.2e' does."

	| parts |
	(self special: aNumber) ifNotNil: [ :special | ^ special ].
	parts := self scientific: aNumber digits: aSize + 1.
	^ String streamContents: [ :stream |
			  (self isNegative: aNumber) ifTrue: [ stream nextPut: $- ].
			  self printMantissa: parts key exponent: parts value on: stream ]
]

{ #category : 'arithmetic' }
JinjaFloats class >> exponentialOf: aFraction [
	"exp(x) = 2^n * exp(r), with r small enough for the series"

	| one logarithm shift rest term sum index |
	one := 1 bitShift: self precision.
	logarithm := self logarithmNearOne: 2.
	shift := (aFraction / logarithm) rounded.
	rest := ((aFraction - (shift * logarithm)) * one) rounded.
	term := sum := one.
	index := 0.
	[ term = 0 or: [ term = -1 ] ] whileFalse: [
			index := index + 1.
			term := term * rest // (one * index).
			sum := sum + term ].
	^ (sum / one * (2 raisedTo: shift)) asFloat
]

{ #category : 'arithmetic' }
JinjaFloats class >> failTooLarge [

	JinjaOverflowError signal: 'Numerical result out of range'
]

{ #category : 'values' }
JinjaFloats class >> finite: aNumber [
	"Answer the number, which must have a value as an integer or a fraction."

	aNumber isFloat ifFalse: [ ^ aNumber ].
	aNumber isNaN ifTrue: [ JinjaValueError signal: 'cannot convert float NaN to integer' ].
	aNumber isInfinite ifTrue: [ JinjaOverflowError signal: 'cannot convert float infinity to integer' ].
	^ aNumber
]

{ #category : 'formatting' }
JinjaFloats class >> fixed: aNumber digits: aSize [
	"Answer the number with exactly this many digits after the point, as '%.2f' does."

	| scaled text |
	(self special: aNumber) ifNotNil: [ :special | ^ special ].
	scaled := self round: (self exact: aNumber) * (10 raisedTo: aSize).
	text := scaled abs printString padLeftTo: aSize + 1 with: $0.
	^ String streamContents: [ :stream |
			  (self isNegative: aNumber) ifTrue: [ stream nextPut: $- ].
			  stream nextPutAll: (text allButLast: aSize).
			  aSize > 0 ifTrue: [
					  stream
						  nextPut: $.;
						  nextPutAll: (text last: aSize) ] ]
]

{ #category : 'arithmetic' }
JinjaFloats class >> floorDivide: aFloat by: anotherFloat [
	"Follow the steps of Python, because each of them rounds."

	| rest quotient floor |
	anotherFloat = 0.0 ifTrue: [ JinjaZeroDivisionError signal: 'float floor division by zero' ].
	rest := self remainder: aFloat by: anotherFloat.
	quotient := aFloat - rest / anotherFloat.
	(rest ~= 0.0 and: [ anotherFloat < 0.0 ~= (rest < 0.0) ]) ifTrue: [ quotient := quotient - 1.0 ].
	quotient isNaN ifTrue: [ ^ quotient ].
	quotient = 0.0 ifTrue: [ ^ self zeroLike: aFloat / anotherFloat ].
	quotient isInfinite ifTrue: [ ^ quotient ].
	floor := quotient floor asFloat.
	^ quotient - floor > 0.5
		  ifTrue: [ floor + 1.0 ]
		  ifFalse: [ floor ]
]

{ #category : 'values' }
JinjaFloats class >> from: aNumber [

	| float |
	aNumber isFloat ifTrue: [ ^ aNumber ].
	float := aNumber asFloat.
	float isInfinite ifTrue: [ JinjaOverflowError signal: 'int too large to convert to float' ].
	^ float
]

{ #category : 'formatting' }
JinjaFloats class >> general: aNumber digits: aSize [
	"Answer the number as '%.6g' does."

	^ self general: aNumber digits: aSize keepZeros: false
]

{ #category : 'formatting' }
JinjaFloats class >> general: aNumber digits: aSize keepZeros: aBoolean [

	| size parts digits exponent |
	(self special: aNumber) ifNotNil: [ :special | ^ special ].
	size := aSize max: 1.
	parts := self scientific: aNumber digits: size.
	digits := parts key.
	exponent := parts value.
	aBoolean ifFalse: [ digits := (digits trimRight: [ :each | each = $0 ]) ifEmpty: [ '0' ] ].
	^ String streamContents: [ :stream |
			  (self isNegative: aNumber) ifTrue: [ stream nextPut: $- ].
			  (exponent >= -4 and: [ exponent < size ])
				  ifFalse: [ self printMantissa: digits exponent: exponent on: stream ]
				  ifTrue: [
						  | text |
						  text := String streamContents: [ :fixed | self printDigits: digits exponent: exponent on: fixed ].
						  (digits size <= (exponent + 1) and: [ aBoolean not or: [ digits size = (exponent + 1) ] ]) ifTrue: [
								  text := text allButLast: (aBoolean
										           ifTrue: [ 1 ]
										           ifFalse: [ 2 ]) ].
						  stream nextPutAll: text ] ]
]

{ #category : 'arithmetic' }
JinjaFloats class >> infinity: anInfinity power: aFloat [

	| result |
	result := aFloat > 0.0
		          ifTrue: [ Float infinity ]
		          ifFalse: [ 0.0 ].
	^ (anInfinity < 0.0 and: [ self isOdd: aFloat ])
		  ifTrue: [ result negated ]
		  ifFalse: [ result ]
]

{ #category : 'formatting' }
JinjaFloats class >> isNegative: aNumber [
	"A zero can be negative. What is not a number has no sign, whatever its bits say."

	^ aNumber isFloat
		  ifTrue: [ aNumber signBit = 1 and: [ aNumber isNaN not ] ]
		  ifFalse: [ aNumber < 0 ]
]

{ #category : 'arithmetic' }
JinjaFloats class >> isOdd: aFloat [

	^ aFloat fractionPart = 0.0 and: [ aFloat asInteger odd ]
]

{ #category : 'arithmetic' }
JinjaFloats class >> logarithmNearOne: aNumber [
	"ln(x) = 2 * (z + z^3/3 + z^5/5 ...) with z = (x - 1) / (x + 1)"

	| one z square power sum index |
	one := 1 bitShift: self precision.
	z := one * (aNumber - 1) // (aNumber + 1).
	square := z * z // one.
	power := sum := z.
	index := 1.
	[ power = 0 ] whileFalse: [
			power := power * square // one.
			index := index + 2.
			sum := sum + (power // index) ].
	^ 2 * sum / one
]

{ #category : 'arithmetic' }
JinjaFloats class >> logarithmOf: aFloat [
	"Answer the natural logarithm of a positive float as a fraction."

	| exponent mantissa |
	exponent := aFloat exponent.
	mantissa := aFloat asTrueFraction / (2 raisedTo: exponent).
	^ (self logarithmNearOne: mantissa) + (exponent * (self logarithmNearOne: 2))
]

{ #category : 'arithmetic' }
JinjaFloats class >> modulo: aFloat by: anotherFloat [
	"Answer what `%` of Python does, whose result has the sign of the second number."

	| rest |
	anotherFloat = 0.0 ifTrue: [ JinjaZeroDivisionError signal: 'float modulo by zero' ].
	rest := self remainder: aFloat by: anotherFloat.
	rest = 0.0 ifTrue: [ ^ self zeroLike: anotherFloat ].
	^ anotherFloat < 0.0 = (rest < 0.0)
		  ifTrue: [ rest ]
		  ifFalse: [ rest + anotherFloat ]
]

{ #category : 'arithmetic' }
JinjaFloats class >> positive: aFloat power: anotherFloat [
	"Compute with more digits than a float has, so that the result is the nearest one."

	| magnitude result |
	magnitude := aFloat ln * anotherFloat.
	magnitude > 710.0 ifTrue: [ self failTooLarge ].
	magnitude < -750.0 ifTrue: [ ^ 0.0 ].
	result := (anotherFloat fractionPart = 0.0 and: [ anotherFloat abs <= 1024.0 ])
		          ifTrue: [ (aFloat asTrueFraction raisedTo: anotherFloat asInteger) asFloat ]
		          ifFalse: [ self exponentialOf: (self logarithmOf: aFloat) * anotherFloat asTrueFraction ].
	result isInfinite ifTrue: [ self failTooLarge ].
	^ result
]

{ #category : 'arithmetic' }
JinjaFloats class >> power: aFloat by: anotherFloat [
	"Answer what `**` of Python does. Each `nan` is an object of its own there, which counts when it is a key."

	(anotherFloat = 0.0 or: [ aFloat = 1.0 ]) ifTrue: [ ^ 1.0 ].
	(aFloat isNaN or: [ anotherFloat isNaN ]) ifTrue: [ ^ Float nan copy ].
	anotherFloat isInfinite ifTrue: [ ^ self power: aFloat byInfinity: anotherFloat ].
	aFloat isInfinite ifTrue: [ ^ self infinity: aFloat power: anotherFloat ].
	aFloat = 0.0 ifTrue: [ ^ self zero: aFloat power: anotherFloat ].
	aFloat > 0.0 ifTrue: [ ^ self positive: aFloat power: anotherFloat ].
	anotherFloat fractionPart = 0.0 ifFalse: [
		JinjaUnsupportedError signal: 'complex numbers, as the power of a negative number to a fraction' ].
	^ (self isOdd: anotherFloat)
		  ifTrue: [ (self positive: aFloat negated power: anotherFloat) negated ]
		  ifFalse: [ self positive: aFloat negated power: anotherFloat ]
]

{ #category : 'arithmetic' }
JinjaFloats class >> power: aFloat byInfinity: anInfinity [

	aFloat abs = 1.0 ifTrue: [ ^ 1.0 ].
	^ anInfinity > 0.0 = (aFloat abs > 1.0)
		  ifTrue: [ Float infinity ]
		  ifFalse: [ 0.0 ]
]

{ #category : 'formatting' }
JinjaFloats class >> powerOfTen: aNumber [
	"Answer the largest power of ten that is not over the positive number."

	| power |
	aNumber >= 1 ifTrue: [ ^ aNumber truncated printString size - 1 ].
	power := aNumber numerator printString size - aNumber denominator printString size + 1.
	[ (10 raisedTo: power) > aNumber ] whileTrue: [ power := power - 1 ].
	^ power
]

{ #category : 'arithmetic' }
JinjaFloats class >> precision [
	"Answer how many binary digits after the point the logarithm and the exponential have."

	^ 200
]

{ #category : 'printing' }
JinjaFloats class >> print: aFloat [
	"Answer Python's repr(): the shortest text that reads back as the same float."

	aFloat isNaN ifTrue: [ ^ 'nan' ].
	aFloat isInfinite ifTrue: [
			^ aFloat > 0
				  ifTrue: [ 'inf' ]
				  ifFalse: [ '-inf' ] ].
	(aFloat abs < 1.0e15 and: [ aFloat fractionPart = 0.0 and: [ aFloat ~= 0.0 ] ]) ifTrue: [ ^ aFloat asInteger printString , '.0' ].
	^ String streamContents: [ :stream |
			  aFloat sign = -1 ifTrue: [ stream nextPut: $- ].
			  (aFloat = 0.0 and: [ aFloat signBit = 1 ]) ifTrue: [ stream nextPut: $- ].
			  aFloat = 0.0
				  ifTrue: [ stream nextPutAll: '0.0' ]
				  ifFalse: [ self printPositive: aFloat abs on: stream ] ]
]

{ #category : 'printing' }
JinjaFloats class >> printDigits: aString exponent: anInteger on: aStream [

	anInteger < 0 ifTrue: [
			aStream nextPutAll: '0.'.
			anInteger negated - 1 timesRepeat: [ aStream nextPut: $0 ].
			^ aStream nextPutAll: aString ].
	aStream
		nextPutAll: ((aString first: (aString size min: anInteger + 1)) padRightTo: anInteger + 1 with: $0);
		nextPut: $.;
		nextPutAll: ((aString allButFirst: (aString size min: anInteger + 1)) ifEmpty: [ '0' ])
]

{ #category : 'printing' }
JinjaFloats class >> printExponent: anInteger on: aStream [

	aStream
		nextPut: (anInteger < 0
				 ifTrue: [ $- ]
				 ifFalse: [ $+ ]);
		nextPutAll: (anInteger abs printString padLeftTo: 2 with: $0)
]

{ #category : 'formatting' }
JinjaFloats class >> printMantissa: aString exponent: anInteger on: aStream [

	aStream nextPut: aString first.
	aString size > 1 ifTrue: [
			aStream
				nextPut: $.;
				nextPutAll: aString allButFirst ].
	aStream nextPut: $e.
	self printExponent: anInteger on: aStream
]

{ #category : 'printing' }
JinjaFloats class >> printPositive: aFloat on: aStream [

	| shortest digits exponent |
	shortest := self shortestDigitsOf: aFloat.
	digits := shortest key.
	exponent := shortest value.
	(exponent between: -4 and: 15)
		ifTrue: [ self printDigits: digits exponent: exponent on: aStream ]
		ifFalse: [
				aStream nextPut: digits first.
				digits size > 1 ifTrue: [
						aStream
							nextPut: $.;
							nextPutAll: digits allButFirst ].
				aStream nextPut: $e.
				self printExponent: exponent on: aStream ]
]

{ #category : 'values' }
JinjaFloats class >> read: aString [
	"Answer the float that is nearest to the decimal number in the string: digits, with a fraction or an exponent."

	| input digits scale exponent |
	input := aString asLowercase readStream.
	digits := input upToAnyOf: '.e' do: [ :separator | input skip: -1 ].
	scale := 0.
	(input peekFor: $.) ifTrue: [
			| fraction |
			fraction := input upTo: $e.
			input atEnd ifFalse: [ input skip: -1 ].
			scale := fraction size negated.
			digits := digits , fraction ].
	exponent := (input peekFor: $e)
		            ifTrue: [ self exponentIn: (input upToEnd copyWithout: $+) ]
		            ifFalse: [ 0 ].
	digits := digits trimLeft: [ :each | each = $0 ].
	digits size > 800 ifTrue: [
			| significant |
			significant := self significantDigitsOf: digits.
			scale := scale + digits size - significant size.
			digits := significant ].
	^ self digits: (digits ifEmpty: [ 0 ] ifNotEmpty: [ digits asInteger ]) scale: scale + exponent
]

{ #category : 'arithmetic' }
JinjaFloats class >> remainder: aFloat by: anotherFloat [
	"Answer what `fmod` of C does: the exact rest, with the sign of the first number."

	| rest |
	(aFloat isNaN or: [ anotherFloat isNaN or: [ aFloat isInfinite ] ]) ifTrue: [ ^ Float nan copy ].
	anotherFloat isInfinite ifTrue: [ ^ aFloat ].
	rest := (aFloat asTrueFraction rem: anotherFloat asTrueFraction) asFloat.
	^ (rest = 0.0 and: [ aFloat signBit = 1 ])
		  ifTrue: [ -0.0 ]
		  ifFalse: [ rest ]
]

{ #category : 'formatting' }
JinjaFloats class >> round: aNumber [
	"Answer the nearest integer, and the even one of two."

	| floor rest |
	floor := aNumber floor.
	rest := aNumber - floor.
	rest < (1 / 2) ifTrue: [ ^ floor ].
	rest > (1 / 2) ifTrue: [ ^ floor + 1 ].
	^ floor even
		  ifTrue: [ floor ]
		  ifFalse: [ floor + 1 ]
]

{ #category : 'computing' }
JinjaFloats class >> round: aNumber to: anInteger [
	"Answer the number with so many digits after the point, or before it when the integer is negative. An integer stays one."

	| scale rounded float |
	aNumber isFloat ifFalse: [
			anInteger >= 0 ifTrue: [ ^ aNumber ].
			anInteger negated > aNumber abs printString size ifTrue: [ ^ 0 ].
			scale := 10 raisedTo: anInteger negated.
			^ (self round: aNumber / scale) * scale ].
	(aNumber isNaN or: [ aNumber isInfinite or: [ anInteger > 323 ] ]) ifTrue: [ ^ aNumber ].
	anInteger < -308 ifTrue: [ ^ self zeroLike: aNumber ].
	rounded := self round: aNumber asTrueFraction * (10 raisedTo: anInteger).
	rounded = 0 ifTrue: [ ^ self zeroLike: aNumber ].
	float := (rounded / (10 raisedTo: anInteger)) asFloat.
	float isInfinite ifTrue: [ JinjaOverflowError signal: 'rounded value too large to represent' ].
	^ float
]

{ #category : 'formatting' }
JinjaFloats class >> scientific: aNumber digits: aSize [
	"Answer that many digits of the number, rounded, and the power of ten of the first one."

	| value exponent digits |
	value := (self exact: aNumber) abs.
	value = 0 ifTrue: [ ^ (String new: aSize withAll: $0) -> 0 ].
	exponent := self powerOfTen: value.
	digits := self round: value * (10 raisedTo: aSize - 1 - exponent).
	digits >= (10 raisedTo: aSize) ifTrue: [
			digits := digits // 10.
			exponent := exponent + 1 ].
	^ digits printString -> exponent
]

{ #category : 'formatting' }
JinjaFloats class >> short: aNumber digits: aSize keepZeros: aBoolean [
	"Answer the number as `format(x, '.4')` does: like '%.4g', but it still looks like a float."

	| size parts digits exponent |
	(self special: aNumber) ifNotNil: [ :special | ^ special ].
	size := aSize max: 1.
	parts := self scientific: aNumber digits: size.
	digits := parts key.
	aBoolean ifFalse: [ digits := (digits trimRight: [ :each | each = $0 ]) ifEmpty: [ '0' ] ].
	exponent := parts value.
	^ String streamContents: [ :stream |
			  (self isNegative: aNumber) ifTrue: [ stream nextPut: $- ].
			  (exponent >= -4 and: [ exponent < (size - 1) ])
				  ifTrue: [ self printDigits: digits exponent: exponent on: stream ]
				  ifFalse: [ self printMantissa: digits exponent: exponent on: stream ] ]
]

{ #category : 'printing' }
JinjaFloats class >> shortestDigitsOf: aFloat [
	"Answer the digits of a positive float, without zeros around them, and the power of ten of the first one."

	| input integer fraction exponent digits |
	input := aFloat printString readStream.
	integer := input upTo: $..
	fraction := input upTo: $e.
	exponent := input atEnd
		            ifTrue: [ 0 ]
		            ifFalse: [ input upToEnd asInteger ].
	exponent := exponent + integer size - 1.
	digits := integer , fraction.
	[ digits size > 1 and: [ digits first = $0 ] ] whileTrue: [
			digits := digits allButFirst.
			exponent := exponent - 1 ].
	digits := digits trimRight: [ :each | each = $0 ].
	^ (self evenDigitsOf: aFloat like: digits) -> exponent
]

{ #category : 'values' }
JinjaFloats class >> significantDigitsOf: aString [
	"Answer the first 800 digits. No float needs more than 767 of them. The last one is a 1 when those after it are not all zero."

	^ (aString first: 799) copyWith: ((aString allButFirst: 799)
			   detect: [ :each | each ~= $0 ]
			   ifFound: [ $1 ]
			   ifNone: [ $0 ])
]

{ #category : 'formatting' }
JinjaFloats class >> special: aNumber [

	^ (aNumber isFloat and: [ aNumber isNaN or: [ aNumber isInfinite ] ]) ifTrue: [ self print: aNumber ]
]

{ #category : 'values' }
JinjaFloats class >> truncate: aNumber [

	^ (self finite: aNumber) truncated
]

{ #category : 'arithmetic' }
JinjaFloats class >> zero: aFloat power: anotherFloat [

	anotherFloat < 0.0 ifTrue: [ JinjaZeroDivisionError signal: '0.0 cannot be raised to a negative power' ].
	^ (self isOdd: anotherFloat)
		  ifTrue: [ aFloat ]
		  ifFalse: [ 0.0 ]
]

{ #category : 'arithmetic' }
JinjaFloats class >> zeroLike: aFloat [

	^ aFloat signBit = 1
		  ifTrue: [ -0.0 ]
		  ifFalse: [ 0.0 ]
]
