"
I am the method `format` of strings, as in `'{0:>5} {name}'.format(1, name=2)`. A field can reach attributes and elements, with the same rules as everywhere in a template. When the string is a safe one, I escape the values.

```smalltalk
(JinjaTemplate fromString: '{{ ""{0:>5}|{x[1]}"".format(1, x=""abc"") }}') render.
	""'    1|b'""
```
"
Class {
	#name : 'JinjaBraceFormat',
	#superclass : 'Object',
	#instVars : [
		'arguments',
		'keywords',
		'isEscaping',
		'run',
		'next'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaBraceFormat class >> in: aRun [

	^ self new setRun: aRun
]

{ #category : 'private' }
JinjaBraceFormat >> argumentNamed: aString [

	| index |
	index := aString ifEmpty: [ self nextIndex ] ifNotEmpty: [ self indexFrom: aString ].
	index ifNil: [ ^ self keywordNamed: aString ].
	aString ifNotEmpty: [
			(next isNotNil and: [ next > 0 ]) ifTrue: [
				JinjaValueError signal: 'cannot switch from automatic field numbering to manual field specification' ].
			next := nil ].
	^ (arguments
		   at: index + 1
		   ifAbsent: [ JinjaIndexError signal: ('Replacement index {1} out of range for positional args tuple' format: { index }) ])
		  asJinjaValue
]

{ #category : 'accessing' }
JinjaBraceFormat >> arguments: aSequence keywords: aDictionary [

	arguments := aSequence.
	keywords := aDictionary
]

{ #category : 'private' }
JinjaBraceFormat >> checkPart: aString [

	aString ifEmpty: [ JinjaValueError signal: 'Empty attribute in format string' ].
	^ aString
]

{ #category : 'private' }
JinjaBraceFormat >> conversionFrom: input [

	| conversion |
	input atEnd ifTrue: [ JinjaValueError signal: 'end of string while looking for conversion specifier' ].
	conversion := input next.
	(input atEnd or: [ input peek = $: ]) ifFalse: [ JinjaValueError signal: 'expected '':'' after conversion specifier' ].
	^ conversion
]

{ #category : 'private' }
JinjaBraceFormat >> convert: aValue with: aCharacterOrNil [

	aCharacterOrNil ifNil: [ ^ aValue ].
	aCharacterOrNil = $s ifTrue: [ ^ run textOf: aValue ].
	aCharacterOrNil = $r ifTrue: [ ^ run printOf: aValue ].
	aCharacterOrNil = $a ifTrue: [ ^ JinjaText asciiOf: (run printOf: aValue) ].
	JinjaValueError signal: 'Unknown conversion specifier ' , aCharacterOrNil asString
]

{ #category : 'private' }
JinjaBraceFormat >> fieldFrom: input [
	"Answer the text up to the brace that closes the field."

	| depth |
	depth := 1.
	^ String streamContents: [ :stream |
			  [
				  input atEnd ifTrue: [ JinjaValueError signal: 'expected ''}'' before end of string' ].
				  input peek = ${ ifTrue: [ depth := depth + 1 ].
				  input peek = $} ifTrue: [ depth := depth - 1 ].
				  depth > 0 ] whileTrue: [ stream nextPut: input next ].
			  input next ]
]

{ #category : 'formatting' }
JinjaBraceFormat >> format: aString [

	^ self format: aString depth: 2
]

{ #category : 'formatting' }
JinjaBraceFormat >> format: aString depth: anInteger [
	"The format of a field may have fields itself, but not those again."

	| input text |
	anInteger < 0 ifTrue: [ JinjaValueError signal: 'Max string recursion exceeded' ].
	input := aString readStream.
	text := String streamContents: [ :output |
			        [ input atEnd ] whileFalse: [
					        | character |
					        character := input next.
					        (character = ${ and: [ (input peekFor: ${) not ])
						        ifTrue: [
								        input atEnd ifTrue: [ JinjaValueError signal: 'Single ''{'' encountered in format string' ].
								        output nextPutAll: (self formatFieldFrom: input depth: anInteger).
								        run checkPositionOf: output ]
						        ifFalse: [
								        (character = $} and: [ (input peekFor: $}) not ]) ifTrue: [
									        JinjaValueError signal: 'Single ''}'' encountered in format string' ].
								        output nextPut: character ] ] ].
	run checkSize: text size.
	^ text
]

{ #category : 'private' }
JinjaBraceFormat >> formatFieldFrom: input depth: anInteger [

	| field name conversion value specification |
	field := (self fieldFrom: input) readStream.
	name := self nameFrom: field.
	conversion := (field peekFor: $!) ifTrue: [ self conversionFrom: field ].
	specification := (field peekFor: $:)
		                 ifTrue: [ field upToEnd ]
		                 ifFalse: [ '' ].
	value := self convert: (self valueNamed: name) with: conversion.
	specification := self format: specification depth: anInteger - 1.
	^ self formatValue: value with: specification
]

{ #category : 'private' }
JinjaBraceFormat >> formatValue: aValue with: aString [

	isEscaping ifFalse: [ ^ JinjaFormatSpec format: aValue with: aString in: run ].
	aValue jinjaType isMarkup ifFalse: [ ^ JinjaText escape: (JinjaFormatSpec format: aValue with: aString in: run) ].
	aString ifNotEmpty: [ JinjaValueError signal: 'Unsupported format specification for Markup.' ].
	^ aValue string
]

{ #category : 'private' }
JinjaBraceFormat >> indexFrom: aString [

	(aString isNotEmpty and: [ aString allSatisfy: [ :each | each between: $0 and: $9 ] ]) ifFalse: [ ^ nil ].
	aString size > 18 ifTrue: [ JinjaValueError signal: 'Too many decimal digits in format string' ].
	^ aString asInteger
]

{ #category : 'accessing' }
JinjaBraceFormat >> isEscaping: aBoolean [

	isEscaping := aBoolean
]

{ #category : 'private' }
JinjaBraceFormat >> keyFrom: input [

	| key |
	key := self upTo: ']' from: input.
	(input peekFor: $]) ifFalse: [ JinjaValueError signal: 'Missing '']'' in format string' ].
	self checkPart: key.
	(input atEnd or: [ '.[' includes: input peek ]) ifFalse: [
		JinjaValueError signal: 'Only ''.'' or ''['' may follow '']'' in format field specifier' ].
	^ (self indexFrom: key) ifNil: [ key ]
]

{ #category : 'private' }
JinjaBraceFormat >> keywordNamed: aString [

	| found |
	keywords jinjaType isUndefined ifTrue: [ keywords failIn: run ].
	found := keywords jinjaType at: aString of: keywords in: run.
	found == JinjaMissing ifFalse: [ ^ found ].
	keywords jinjaType isMapping ifTrue: [ JinjaKeyError signal: (JinjaText quote: aString) ].
	JinjaTypeError signal: ('{1} is no mapping' format: { (JinjaText quote: (keywords jinjaType nameOf: keywords)) })
]

{ #category : 'private' }
JinjaBraceFormat >> nameFrom: input [
	"Answer the text up to the conversion or the format. A key in brackets can have their marks in it."

	| isInside |
	isInside := false.
	^ String streamContents: [ :stream |
			  [ input atEnd not and: [ isInside or: [ (input peek = $! or: [ input peek = $: ]) not ] ] ] whileTrue: [
					  | character |
					  character := input next.
					  character = ${ ifTrue: [ JinjaValueError signal: 'unexpected ''{'' in field name' ].
					  character = $[ ifTrue: [ isInside := true ].
					  character = $] ifTrue: [ isInside := false ].
					  stream nextPut: character ] ]
]

{ #category : 'private' }
JinjaBraceFormat >> nextIndex [

	next ifNil: [ JinjaValueError signal: 'cannot switch from manual field specification to automatic field numbering' ].
	next := next + 1.
	^ next - 1
]

{ #category : 'initialization' }
JinjaBraceFormat >> setRun: aRun [

	run := aRun.
	isEscaping := false.
	next := 0
]

{ #category : 'private' }
JinjaBraceFormat >> upTo: aString from: input [

	^ String streamContents: [ :stream |
		  [ input atEnd not and: [ (aString includes: input peek) not ] ] whileTrue: [ stream nextPut: input next ] ]
]

{ #category : 'private' }
JinjaBraceFormat >> valueNamed: aString [
	"The name is a number, a name or nothing, then attributes and elements."

	| input first value |
	input := aString readStream.
	first := self upTo: '.[' from: input.
	value := self argumentNamed: first.
	[ input atEnd ] whileFalse: [
			value := input next = $.
				         ifTrue: [ run attribute: (self checkPart: (self upTo: '.[' from: input)) of: value ]
				         ifFalse: [ run itemOf: value at: (self keyFrom: input) ] ].
	^ value
]
