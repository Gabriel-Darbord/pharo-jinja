"
I am one field of a JinjaPercentFormat, such as `%-5d`: my flags, my width, my precision, and the letter that says how to write the value.
"
Class {
	#name : 'JinjaPercentField',
	#superclass : 'Object',
	#instVars : [
		'flags',
		'width',
		'precision',
		'type'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'accessing' }
JinjaPercentField >> flags: aString [

	flags := aString
]

{ #category : 'formatting' }
JinjaPercentField >> formatNumber: aNumber [

	| text |
	text := JinjaNumberFormat new
		        sign: self sign;
		        isAlternate: (flags includes: $#);
		        precision: precision;
		        type: type;
		        textOf: aNumber width: (((flags includes: $0) and: [ (flags includes: $-) not ])
				         ifTrue: [ width ]
				         ifFalse: [ 0 ]).
	^ self pad: text
]

{ #category : 'formatting' }
JinjaPercentField >> formatText: aString [

	^ self pad: (precision ifNil: [ aString ] ifNotNil: [ aString first: (precision min: aString size) ])
]

{ #category : 'initialization' }
JinjaPercentField >> initialize [

	super initialize.
	flags := ''.
	width := 0
]

{ #category : 'formatting' }
JinjaPercentField >> pad: aString [
	"Answer the text with spaces up to the width."

	^ (flags includes: $-)
		  ifTrue: [ aString padRightTo: width ]
		  ifFalse: [ aString padLeftTo: width ]
]

{ #category : 'accessing' }
JinjaPercentField >> precision [

	^ precision
]

{ #category : 'accessing' }
JinjaPercentField >> precision: anInteger [

	precision := anInteger max: 0
]

{ #category : 'formatting' }
JinjaPercentField >> sign [

	(flags includes: $+) ifTrue: [ ^ $+ ].
	^ (flags includes: $ )
		  ifTrue: [ $  ]
		  ifFalse: [ $- ]
]

{ #category : 'accessing' }
JinjaPercentField >> type [

	^ type
]

{ #category : 'accessing' }
JinjaPercentField >> type: aCharacter [

	type := aCharacter
]

{ #category : 'accessing' }
JinjaPercentField >> width [

	^ width
]

{ #category : 'accessing' }
JinjaPercentField >> width: anInteger [
	"A negative width means the left side."

	width := anInteger abs.
	anInteger < 0 ifTrue: [ flags := flags , '-' ]
]
