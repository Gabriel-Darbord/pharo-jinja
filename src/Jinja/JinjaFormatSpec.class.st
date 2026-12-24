"
I am what comes after the colon in a field of `format`, such as `>10`, `+.2f` or `,`: how to write a value, and how to fill the place around it.

```smalltalk
(JinjaTemplate fromString: '{{ ""{:,.2f}"".format(1234567.891) }}') render.
	""'1,234,567.89'""
```
"
Class {
	#name : 'JinjaFormatSpec',
	#superclass : 'Object',
	#instVars : [
		'text',
		'fill',
		'alignment',
		'sign',
		'isAlternate',
		'isPositiveZero',
		'width',
		'grouping',
		'precision',
		'type'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'formatting' }
JinjaFormatSpec class >> format: aValue with: aString in: aRun [
	"Answer what `format(value, 'spec')` does."

	| type |
	aString ifEmpty: [ ^ aRun textOf: aValue ].
	type := aValue jinjaType.
	(type isText or: [ type isNumeric ]) ifFalse: [
		JinjaTypeError signal: ('unsupported format string passed to {1}.__format__' format: { (type nameOf: aValue) }) ].
	^ (self new parse: aString for: aValue) format: aValue in: aRun
]

{ #category : 'parsing' }
JinjaFormatSpec >> checkGrouping [

	| allowed |
	(grouping isNil or: [ type isNil ]) ifTrue: [ ^ self ].
	allowed := grouping = $,
		           ifTrue: [ 'defgEFG%' ]
		           ifFalse: [ 'defgEFG%boxX' ].
	(allowed includes: type) ifFalse: [
			JinjaValueError signal: ('Cannot specify {1} with {2}.' format: {
						 (JinjaText quote: grouping asString).
						 (JinjaText quote: type asString) }) ]
]

{ #category : 'formatting' }
JinjaFormatSpec >> failFor: aValue [

	JinjaValueError signal: ('Unknown format code {1} for object of type {2}' format: {
				 (JinjaText quote: type asString).
				 (JinjaText quote: (aValue jinjaType nameOf: aValue)) })
]

{ #category : 'formatting' }
JinjaFormatSpec >> failText: aString [

	JinjaValueError signal: aString , ' not allowed in string format specifier'
]

{ #category : 'formatting' }
JinjaFormatSpec >> format: aValue in: aRun [

	| valueType |
	aRun checkSize: (width ifNil: [ 0 ]) + (precision ifNil: [ 0 ]).
	valueType := aValue jinjaType.
	valueType isText ifTrue: [ ^ self formatText: (valueType stringOf: aValue) ].
	^ (valueType isIntegral and: [ self isForFloats not ])
		  ifTrue: [ self formatInteger: (valueType numberFrom: aValue) of: aValue ]
		  ifFalse: [ self formatFloat: (JinjaFloats from: (valueType numberFrom: aValue)) of: aValue ]
]

{ #category : 'formatting' }
JinjaFormatSpec >> formatCharacter: anInteger [

	sign ifNotNil: [ JinjaValueError signal: 'Sign not allowed with integer format specifier ''c''' ].
	isAlternate ifTrue: [ JinjaValueError signal: 'Alternate form (#) not allowed with integer format specifier ''c''' ].
	(anInteger between: 0 and: 16r10FFFF) ifFalse: [ JinjaOverflowError signal: '%c arg not in range(0x110000)' ].
	^ self
		  pad: {
				  ''.
				  (Character value: anInteger) asString }
		  alignment: $>
]

{ #category : 'formatting' }
JinjaFormatSpec >> formatFloat: aFloat of: aValue [

	(type isNil or: [ self isForFloats or: [ type = $n ] ]) ifFalse: [ self failFor: aValue ].
	^ self formatNumber: aFloat type: (type = $n
			   ifTrue: [ $g ]
			   ifFalse: [ type ])
]

{ #category : 'formatting' }
JinjaFormatSpec >> formatInteger: anInteger of: aValue [

	(type isNil or: [ 'dbcoxXn' includes: type ]) ifFalse: [ self failFor: aValue ].
	precision ifNotNil: [ JinjaValueError signal: 'Precision not allowed in integer format specifier' ].
	isPositiveZero ifTrue: [
		JinjaValueError signal: 'Negative zero coercion (z) not allowed in format specifier with integer presentation type' ].
	type = $c ifTrue: [ ^ self formatCharacter: anInteger ].
	^ self formatNumber: anInteger type: (type ifNil: [ $d ])
]

{ #category : 'formatting' }
JinjaFormatSpec >> formatNumber: aNumber type: aCharacterOrNil [

	| hasZeros parts |
	hasZeros := fill = $0 and: [ alignment = $= ].
	parts := JinjaNumberFormat new
		         sign: (sign ifNil: [ $- ]);
		         isAlternate: isAlternate;
		         isPositiveZero: isPositiveZero;
		         grouping: grouping;
		         precision: precision;
		         type: aCharacterOrNil;
		         partsOf: aNumber width: (hasZeros
				          ifTrue: [ width ifNil: [ 0 ] ]
				          ifFalse: [ 0 ]).
	^ self pad: parts alignment: $>
]

{ #category : 'formatting' }
JinjaFormatSpec >> formatText: aString [

	sign ifNotNil: [ self failText: (sign = Character space ifTrue: [ 'Space' ] ifFalse: [ 'Sign' ]) ].
	isPositiveZero ifTrue: [ JinjaValueError signal: 'Negative zero coercion (z) not allowed in string format specifier' ].
	isAlternate ifTrue: [ self failText: 'Alternate form (#)' ].
	alignment = $= ifTrue: [ self failText: '''='' alignment' ].
	(type isNil or: [ type = $s ]) ifFalse: [ self failFor: '' ].
	^ self
		  pad: {
				  ''.
				  (precision ifNil: [ aString ] ifNotNil: [ aString first: (precision min: aString size) ]) }
		  alignment: $<
]

{ #category : 'parsing' }
JinjaFormatSpec >> integerFrom: input [

	| digits |
	digits := String streamContents: [ :stream |
		          [ input atEnd not and: [ input peek between: $0 and: $9 ] ] whileTrue: [ stream nextPut: input next ] ].
	digits size > 18 ifTrue: [ JinjaValueError signal: 'Too many decimal digits in format string' ].
	^ digits ifNotEmpty: [ digits asInteger ] ifEmpty: [ nil ]
]

{ #category : 'formatting' }
JinjaFormatSpec >> isForFloats [

	^ type isNotNil and: [ 'eEfFgG%' includes: type ]
]

{ #category : 'formatting' }
JinjaFormatSpec >> pad: parts alignment: aCharacter [
	"Fill the place around the text. With `=`, the place is between the sign and the digits."

	| missing filling place left |
	missing := (width ifNil: [ 0 ]) - parts first size - parts second size max: 0.
	filling := fill ifNil: [ $  ].
	place := alignment ifNil: [ aCharacter ].
	place = $= ifTrue: [ ^ parts first , (String new: missing withAll: filling) , parts second ].
	left := place = $<
		        ifTrue: [ 0 ]
		        ifFalse: [
				        place = $^
					        ifTrue: [ missing // 2 ]
					        ifFalse: [ missing ] ].
	^ (String new: left withAll: filling) , parts first , parts second , (String new: missing - left withAll: filling)
]

{ #category : 'parsing' }
JinjaFormatSpec >> parse: aString for: aValue [

	| input |
	text := aString.
	input := aString readStream.
	self parseAlignmentFrom: input.
	(input atEnd not and: [ ' +-' includes: input peek ]) ifTrue: [ sign := input next ].
	isPositiveZero := input peekFor: $z.
	isAlternate := input peekFor: $#.
	(fill isNil and: [ input peekFor: $0 ]) ifTrue: [
			fill := $0.
			(alignment isNil and: [ aValue jinjaType isNumeric ]) ifTrue: [ alignment := $= ] ].
	width := self integerFrom: input.
	self parseGroupingFrom: input.
	(input peekFor: $.) ifTrue: [
		precision := (self integerFrom: input) ifNil: [ JinjaValueError signal: 'Format specifier missing precision' ] ].
	input atEnd ifFalse: [ type := input next ].
	input atEnd ifFalse: [
			JinjaValueError signal: ('Invalid format specifier {1} for object of type {2}' format: {
						 (JinjaText quote: aString).
						 (JinjaText quote: (aValue jinjaType nameOf: aValue)) }) ].
	(type isNil and: [ aValue jinjaType isText ]) ifTrue: [ type := $s ].
	self checkGrouping
]

{ #category : 'parsing' }
JinjaFormatSpec >> parseAlignmentFrom: input [

	(text size > 1 and: [ '<>=^' includes: text second ]) ifTrue: [
			fill := input next.
			^ alignment := input next ].
	(text isNotEmpty and: [ '<>=^' includes: text first ]) ifTrue: [ alignment := input next ]
]

{ #category : 'parsing' }
JinjaFormatSpec >> parseGroupingFrom: input [

	(input atEnd not and: [ ',_' includes: input peek ]) ifFalse: [ ^ self ].
	grouping := input next.
	(input atEnd not and: [ ',_' includes: input peek ]) ifTrue: [
			JinjaValueError signal: (input peek = grouping
					 ifTrue: [ 'Cannot specify {1} with {1}.' format: { (JinjaText quote: grouping asString) } ]
					 ifFalse: [ 'Cannot specify both '','' and ''_''.' ]) ]
]
