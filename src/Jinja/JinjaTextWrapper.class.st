"
I break a text into lines, as `textwrap.wrap` of Python does. The filter `wordwrap` uses me.

```smalltalk
(JinjaTemplate fromString: '{{ ""a well-known text"" | wordwrap(10, wrapstring=""|"") }}') render
	""'a well-|known text'""
```
"
Class {
	#name : 'JinjaTextWrapper',
	#superclass : 'Object',
	#instVars : [
		'width',
		'breaksLongWords',
		'breaksOnHyphens',
		'run'
	],
	#category : 'Jinja-Filters',
	#package : 'Jinja',
	#tag : 'Filters'
}

{ #category : 'instance creation' }
JinjaTextWrapper class >> width: anInteger [

	^ self new width: anInteger
]

{ #category : 'private' }
JinjaTextWrapper >> breakPartAt: anIndex of: parts onto: aLine size: anInteger [
	"The part is longer than a line. Answer the index of the part to go on with."

	| part end |
	((run isTrue: breaksLongWords) and: [ width > anInteger ]) ifFalse: [
			aLine ifNotEmpty: [ ^ anIndex ].
			aLine addLast: (parts at: anIndex).
			^ anIndex + 1 ].
	width isInteger ifFalse: [ JinjaTypeError signal: 'slice indices must be integers or None or have an __index__ method' ].
	part := parts at: anIndex.
	end := self endOfPart: part within: width - anInteger.
	aLine addLast: (part first: end).
	parts at: anIndex put: (part allButFirst: end).
	^ anIndex
]

{ #category : 'accessing' }
JinjaTextWrapper >> breaksLongWords: aValue [
	"Take a value of the template. Python looks at it only when a word is too long."

	breaksLongWords := aValue
]

{ #category : 'accessing' }
JinjaTextWrapper >> breaksOnHyphens: aValue [
	"Take a value of the template. A line ends after a hyphen between two words only for `true` itself, and inside a word that is too long for each value that counts as true."

	breaksOnHyphens := aValue
]

{ #category : 'private' }
JinjaTextWrapper >> endOfPart: aString within: anInteger [

	| hyphen |
	(run isTrue: breaksOnHyphens) ifFalse: [ ^ anInteger ].
	hyphen := JinjaText
		          lastIndexOf: '-'
		          in: aString
		          from: 1
		          to: anInteger.
	^ (hyphen > 1 and: [ (aString first: hyphen - 1) anySatisfy: [ :each | each ~= $- ] ])
		  ifTrue: [ hyphen ]
		  ifFalse: [ anInteger ]
]

{ #category : 'private' }
JinjaTextWrapper >> endOfPartOf: aString from: start [

	| end isSpace |
	end := start.
	isSpace := self isSpace: (aString at: start).
	(isSpace not and: [ breaksOnHyphens == true and: [ self has: aString dashAt: start ] ]) ifTrue: [
			[ (aString at: end + 1) = $- ] whileTrue: [ end := end + 1 ].
			^ end ].
	[
		end < aString size and: [
			(self isSpace: (aString at: end + 1)) = isSpace and: [ isSpace or: [ (self may: aString breakAfter: end) not ] ] ] ]
		whileTrue: [ end := end + 1 ].
	^ end
]

{ #category : 'testing' }
JinjaTextWrapper >> has: aString dashAt: anIndex [
	"Answer whether there are two or more hyphens between two words."

	| index |
	(anIndex > 1 and: [ self isWordOrMark: (aString at: anIndex - 1) ]) ifFalse: [ ^ false ].
	index := anIndex.
	[ index <= aString size and: [ (aString at: index) = $- ] ] whileTrue: [ index := index + 1 ].
	^ index >= (anIndex + 2) and: [ index <= aString size and: [ JinjaText isWord: (aString at: index) ] ]
]

{ #category : 'initialization' }
JinjaTextWrapper >> initialize [

	super initialize.
	breaksLongWords := breaksOnHyphens := true
]

{ #category : 'testing' }
JinjaTextWrapper >> is: aString hyphenAt: anIndex [
	"Answer whether the hyphen follows two letters, or a letter, a hyphen and a letter."

	(self is: aString letterAt: anIndex - 1) ifFalse: [ ^ false ].
	^ (self is: aString letterAt: anIndex - 2) or: [
		  (aString at: anIndex - 2 ifAbsent: [ nil ]) = $- and: [ self is: aString letterAt: anIndex - 3 ] ]
]

{ #category : 'testing' }
JinjaTextWrapper >> is: aString letterAt: anIndex [
	"The underscore counts as a letter."

	| character |
	(anIndex between: 1 and: aString size) ifFalse: [ ^ false ].
	character := aString at: anIndex.
	^ (JinjaText isWord: character) and: [ (JinjaUnicode isDecimal: character) not ]
]

{ #category : 'testing' }
JinjaTextWrapper >> isBlank: aString [

	^ aString allSatisfy: [ :each | JinjaText isSpace: each ]
]

{ #category : 'testing' }
JinjaTextWrapper >> isSpace: aCharacter [
	"Lines are only broken at the space characters of ASCII."

	^ #( 9 10 11 12 13 32 ) includes: aCharacter asInteger
]

{ #category : 'testing' }
JinjaTextWrapper >> isWordOrMark: aCharacter [

	^ (JinjaText isWord: aCharacter) or: [ '!"''&.,?' includes: aCharacter ]
]

{ #category : 'wrapping' }
JinjaTextWrapper >> linesOf: aString [

	| lines parts index line size |
	lines := OrderedCollection new.
	parts := self partsOf: aString.
	index := 1.
	[ index <= parts size ] whileTrue: [
			run tick.
			(lines isNotEmpty and: [ self isBlank: (parts at: index) ]) ifTrue: [ index := index + 1 ].
			line := OrderedCollection new.
			size := 0.
			[ index <= parts size and: [ size + (parts at: index) size <= width ] ] whileTrue: [
					line addLast: (parts at: index).
					size := size + (parts at: index) size.
					index := index + 1 ].
			(index <= parts size and: [ (parts at: index) size > width ]) ifTrue: [
					index := self
						         breakPartAt: index
						         of: parts
						         onto: line
						         size: size ].
			(line isNotEmpty and: [ self isBlank: line last ]) ifTrue: [ line removeLast ].
			line ifNotEmpty: [ lines addLast: ('' join: line) ] ].
	^ lines
]

{ #category : 'testing' }
JinjaTextWrapper >> may: aString breakAfter: anIndex [
	"Answer whether a line may end after the character, which another one of the word follows."

	breaksOnHyphens == true ifFalse: [ ^ false ].
	(self has: aString dashAt: anIndex + 1) ifTrue: [ ^ true ].
	((aString at: anIndex) = $- and: [ self is: aString hyphenAt: anIndex ]) ifFalse: [ ^ false ].
	^ (self is: aString letterAt: anIndex + 1) and: [
			  (self is: aString letterAt: anIndex + 2) or: [
				  (aString at: anIndex + 2 ifAbsent: [ nil ]) = $- and: [ self is: aString letterAt: anIndex + 3 ] ] ]
]

{ #category : 'private' }
JinjaTextWrapper >> partsOf: aString [
	"Answer the parts between which a line may end. Together they are the string."

	| parts start end |
	parts := OrderedCollection new.
	start := 1.
	[ start <= aString size ] whileTrue: [
			run tick.
			end := self endOfPartOf: aString from: start.
			parts addLast: (aString copyFrom: start to: end).
			start := end + 1 ].
	^ parts
]

{ #category : 'accessing' }
JinjaTextWrapper >> run: aRun [
	"The rendering has a limit on its time."

	run := aRun
]

{ #category : 'accessing' }
JinjaTextWrapper >> width: anInteger [

	width := anInteger
]
