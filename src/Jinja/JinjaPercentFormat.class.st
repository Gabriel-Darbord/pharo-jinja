"
I am the operator % between a string and values, as in `'%05.1f' % x`. When the string is a safe one, I escape the values.

```smalltalk
(JinjaTemplate fromString: '{{ ""%s has %05.1f"" % (""tea"", 2.25) }}') render.
	""'tea has 002.2'""
```
"
Class {
	#name : 'JinjaPercentFormat',
	#superclass : 'Object',
	#instVars : [
		'input',
		'arguments',
		'argumentCount',
		'mapping',
		'isEscaping',
		'run'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaPercentFormat class >> on: aString in: aRun [

	^ self new setText: aString run: aRun
]

{ #category : 'private' }
JinjaPercentFormat >> characterFrom: aValue [

	| type |
	type := aValue jinjaType.
	isEscaping ifFalse: [
			type isIntegral ifTrue: [
					((type numberFrom: aValue) between: 0 and: 16r10FFFF) ifFalse: [ JinjaOverflowError signal: '%c arg not in range(0x110000)' ].
					^ (Character value: (type numberFrom: aValue)) asString ].
			(type isText and: [ (type stringOf: aValue) size = 1 ]) ifTrue: [ ^ type stringOf: aValue ] ].
	JinjaTypeError signal: '%c requires int or char'
]

{ #category : 'private' }
JinjaPercentFormat >> charactersIn: aString [

	^ String streamContents: [ :stream |
		  [ input atEnd not and: [ aString includes: input peek ] ] whileTrue: [ stream nextPut: input next ] ]
]

{ #category : 'private' }
JinjaPercentFormat >> checkDigitsOf: aValue [

	aValue jinjaType isIntegral ifTrue: [ run textOf: aValue ]
]

{ #category : 'private' }
JinjaPercentFormat >> escape: aString [

	^ isEscaping
		  ifTrue: [ JinjaText escape: aString ]
		  ifFalse: [ aString ]
]

{ #category : 'private' }
JinjaPercentFormat >> escape: aString of: aValue [

	^ aValue jinjaType isMarkup
		  ifTrue: [ aString ]
		  ifFalse: [ self escape: aString ]
]

{ #category : 'private' }
JinjaPercentFormat >> exactIntegerFrom: aValue for: aCharacter [

	| type |
	type := aValue jinjaType.
	(type isIntegral and: [ isEscaping not ]) ifTrue: [ ^ type numberFrom: aValue ].
	JinjaTypeError signal: ('%{1} format: an integer is required, not {2}' format: {
				 aCharacter asString.
				 (type nameOf: aValue) })
]

{ #category : 'private' }
JinjaPercentFormat >> floatFrom: aValue [

	| type |
	type := aValue jinjaType.
	type isNumeric ifTrue: [ ^ JinjaFloats from: (type numberFrom: aValue) ].
	(self isHelped: aValue) ifTrue: [ ^ type floatFrom: aValue in: run ].
	JinjaTypeError signal: 'must be real number, not ' , (type nameOf: aValue)
]

{ #category : 'formatting' }
JinjaPercentFormat >> format: aValue [

	| text |
	arguments := aValue jinjaType isTuple
		             ifTrue: [ aValue ]
		             ifFalse: [ { aValue } ].
	mapping := (self isMapping: aValue) ifTrue: [ aValue ].
	text := String streamContents: [ :output |
			        [
				        output nextPutAll: self upToField.
				        input atEnd ] whileFalse: [
					        input next.
					        output nextPutAll: self nextField.
					        run tick; checkPositionOf: output ] ].
	(argumentCount < arguments size and: [ mapping isNil ]) ifTrue: [
		JinjaTypeError signal: 'not all arguments converted during string formatting' ].
	run checkSize: text size.
	^ text
]

{ #category : 'private' }
JinjaPercentFormat >> format: aValue with: aField [

	| type |
	type := aField type.
	type = $s ifTrue: [ ^ aField formatText: (self escape: (run textOf: aValue) of: aValue) ].
	type = $r ifTrue: [ ^ aField formatText: (self escape: (run printOf: aValue)) ].
	type = $a ifTrue: [ ^ aField formatText: (self escape: (JinjaText asciiOf: (run printOf: aValue))) ].
	type = $c ifTrue: [ ^ aField pad: (self characterFrom: aValue) ].
	('diu' includes: type) ifTrue: [
			self checkDigitsOf: aValue.
			aField type: $d.
			^ aField formatNumber: (self integerFrom: aValue for: type) ].
	('oxX' includes: type) ifTrue: [ ^ aField formatNumber: (self exactIntegerFrom: aValue for: type) ].
	('eEfFgG' includes: type) ifTrue: [ ^ aField formatNumber: (self floatFrom: aValue) ].
	JinjaValueError signal: ('unsupported format character {1} (0x{2}) at index {3}' format: {
				 (JinjaText quote: type asString).
				 (type asInteger printStringBase: 16) asLowercase.
				 (input position - 1) })
]

{ #category : 'private' }
JinjaPercentFormat >> integerFrom: aValue for: aCharacter [

	| type |
	type := aValue jinjaType.
	type isNumeric ifTrue: [ ^ JinjaFloats truncate: (type numberFrom: aValue) ].
	(self isHelped: aValue) ifTrue: [ ^ type integerFrom: aValue in: run ].
	JinjaTypeError signal: ('%{1} format: a real number is required, not {2}' format: {
				 aCharacter asString.
				 (type nameOf: aValue) })
]

{ #category : 'private' }
JinjaPercentFormat >> integerOrArgument [
	"Answer the number at this place, or the next argument for a star, or nil."

	| digits value |
	(input peekFor: $*) ifFalse: [
			digits := self charactersIn: '0123456789'.
			digits size > 18 ifTrue: [ JinjaValueError signal: 'width too big' ].
			^ digits ifEmpty: [ nil ] ifNotEmpty: [ digits asInteger ] ].
	value := self nextArgument.
	value jinjaType isIntegral ifFalse: [ JinjaTypeError signal: '* wants int' ].
	^ value jinjaType numberFrom: value
]

{ #category : 'accessing' }
JinjaPercentFormat >> isEscaping: aBoolean [

	isEscaping := aBoolean
]

{ #category : 'private' }
JinjaPercentFormat >> isHelped: aValue [
	"Answer whether the value has the conversions of Python's `int` and `float`, which the format does not use for a string. A safe string wraps its arguments in an object that does."

	^ isEscaping or: [ aValue jinjaType isUndefined ]
]

{ #category : 'private' }
JinjaPercentFormat >> isMapping: aValue [
	"Answer whether Python takes the value for something with keys. It does so for a list, too."

	| type |
	type := aValue jinjaType.
	^ type isTuple not and: [ type isText not and: [ type isUndefined or: [ type isIndexed: aValue ] ] ]
]

{ #category : 'private' }
JinjaPercentFormat >> keyedValue [
	"Read the key up to the bracket that closes it, and answer its value."

	| key depth found |
	mapping ifNil: [ JinjaTypeError signal: 'format requires a mapping' ].
	depth := 1.
	key := String streamContents: [ :stream |
			       [
				       input atEnd ifTrue: [ JinjaValueError signal: 'incomplete format key' ].
				       input peek = $( ifTrue: [ depth := depth + 1 ].
				       input peek = $) ifTrue: [ depth := depth - 1 ].
				       depth > 0 ] whileTrue: [ stream nextPut: input next ] ].
	input next.
	arguments := #(  ).
	mapping jinjaType isUndefined ifTrue: [ mapping failIn: run ].
	found := mapping jinjaType at: key of: mapping in: run.
	found == JinjaMissing ifFalse: [ ^ found ].
	mapping jinjaType isMapping ifTrue: [ JinjaKeyError signal: (JinjaText quote: key) ].
	JinjaTypeError signal: ('{1} indices must be integers or slices, not str' format: { (mapping jinjaType nameOf: mapping) })
]

{ #category : 'private' }
JinjaPercentFormat >> nextArgument [

	argumentCount := argumentCount + 1.
	^ arguments at: argumentCount ifAbsent: [ JinjaTypeError signal: 'not enough arguments for format string' ]
]

{ #category : 'private' }
JinjaPercentFormat >> nextField [
	"Only `%%` stands for the sign itself. With something between, as in `%5%`, it is a letter that Python does not know."

	| field value |
	(input peekFor: $%) ifTrue: [ ^ '%' ].
	field := JinjaPercentField new.
	value := (input peekFor: $()
		         ifTrue: [ self keyedValue ]
		         ifFalse: [ JinjaMissing ].
	field flags: (self charactersIn: '-+ #0').
	self integerOrArgument ifNotNil: [ :width | field width: width ].
	(input peekFor: $.) ifTrue: [ field precision: (self integerOrArgument ifNil: [ 0 ]) ].
	run checkSize: field width + (field precision ifNil: [ 0 ]).
	(input atEnd not and: [ 'hlL' includes: input peek ]) ifTrue: [ input next ].
	input atEnd ifTrue: [ JinjaValueError signal: 'incomplete format' ].
	field type: input next.
	value == JinjaMissing ifTrue: [ value := self nextArgument ].
	^ self format: value asJinjaValue with: field
]

{ #category : 'initialization' }
JinjaPercentFormat >> setText: aString run: aRun [

	input := aString readStream.
	run := aRun.
	isEscaping := false.
	argumentCount := 0
]

{ #category : 'private' }
JinjaPercentFormat >> upToField [

	^ String streamContents: [ :stream | [ input atEnd not and: [ input peek ~= $% ] ] whileTrue: [ stream nextPut: input next ] ]
]
