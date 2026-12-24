"
I know how Python looks at characters and strings, where that differs from Pharo: what a space or an identifier is, and how a string is written in source. All my messages are on the class side.

```smalltalk
JinjaText quote: 'it is'. ""'''it is'''""
JinjaText quote: 'it''s'. ""'""""it''s""""'""
```
"
Class {
	#name : 'JinjaText',
	#superclass : 'Object',
	#classVars : [
		'HiddenNames',
		'SpecialCharacters'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'printing' }
JinjaText class >> asciiOf: aString [
	"Answer the string with an escape for each character that is not in ASCII."

	^ String streamContents: [ :stream |
			  aString do: [ :each |
					  each asInteger < 128
						  ifTrue: [ stream nextPut: each ]
						  ifFalse: [ self escape: each on: stream ] ] ]
]

{ #category : 'searching' }
JinjaText class >> bordersOf: aPart from: origin by: aStep [
	"Answer for each beginning of the part how much of its own beginning it ends with. This is where the search goes on after a character that is different."

	| borders matched |
	borders := Array new: aPart size withAll: 0.
	matched := 0.
	2 to: aPart size do: [ :index |
			| character |
			character := aPart at: index * aStep + origin.
			[ matched > 0 and: [ (aPart at: (matched + 1) * aStep + origin) ~= character ] ] whileTrue: [ matched := borders at: matched ].
			(aPart at: (matched + 1) * aStep + origin) = character ifTrue: [ matched := matched + 1 ].
			borders at: index put: matched ].
	^ borders
]

{ #category : 'quoting' }
JinjaText class >> characterFrom: input size: aSize name: aString [

	| code |
	code := 0.
	aSize timesRepeat: [
			(input atEnd or: [ (input peek asInteger < 128 and: [ input peek digitValue between: 0 and: 15 ]) not ]) ifTrue: [
				self error: (String streamContents: [ :stream | stream << 'truncated ' << aString << ' escape' ]) ].
			code := code * 16 + input next digitValue ].
	code > 16r10FFFF ifTrue: [ self error: 'illegal Unicode character' ].
	^ code asCharacter
]

{ #category : 'searching' }
JinjaText class >> does: aString have: aPart at: anIndex [

	anIndex + aPart size - 1 > aString size ifTrue: [ ^ false ].
	1 to: aPart size do: [ :each | (aString at: anIndex + each - 1) = (aPart at: each) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'escaping' }
JinjaText class >> escape: aString [
	"Answer the string with what has a meaning in HTML replaced."

	^ self replace: self specialCharacters in: aString with: [ :each :stream | stream nextPutAll: (self escapeCharacter: each) ]
]

{ #category : 'quoting' }
JinjaText class >> escape: aCharacter on: aStream [

	| code |
	code := aCharacter asInteger.
	code = 10 ifTrue: [ ^ aStream nextPutAll: '\n' ].
	code = 13 ifTrue: [ ^ aStream nextPutAll: '\r' ].
	code = 9 ifTrue: [ ^ aStream nextPutAll: '\t' ].
	code < 256 ifTrue: [
			^ self
				  hexadecimal: code
				  size: 2
				  prefix: '\x'
				  on: aStream ].
	code < 65536 ifTrue: [
			^ self
				  hexadecimal: code
				  size: 4
				  prefix: '\u'
				  on: aStream ].
	self
		hexadecimal: code
		size: 8
		prefix: '\U'
		on: aStream
]

{ #category : 'escaping' }
JinjaText class >> escapeCharacter: aCharacter [

	aCharacter = $& ifTrue: [ ^ '&amp;' ].
	aCharacter = $< ifTrue: [ ^ '&lt;' ].
	aCharacter = $> ifTrue: [ ^ '&gt;' ].
	aCharacter = $' ifTrue: [ ^ '&#39;' ].
	aCharacter = $" ifTrue: [ ^ '&#34;' ].
	^ aCharacter asString
]

{ #category : 'values' }
JinjaText class >> expandTabs: aString to: aSize [

	| column |
	column := 0.
	^ String streamContents: [ :stream |
			  aString do: [ :each |
					  each = Character tab
						  ifTrue: [
								  aSize > 0 ifTrue: [
										  stream next: aSize - (column \\ aSize) put: $ .
										  column := 0 ] ]
						  ifFalse: [
								  stream nextPut: each.
								  column := (each = Character lf or: [ each = Character cr ])
									            ifTrue: [ 0 ]
									            ifFalse: [ column + 1 ] ] ] ]
]

{ #category : 'values' }
JinjaText class >> from: aString cut: aStart to: aStop [
	"Answer the string without the parts between the two marks."

	| start stop position |
	position := 1.
	^ String new: aString size streamContents: [ :stream |
			  [
				  start := self
					           indexOf: aStart
					           in: aString
					           from: position
					           to: aString size.
				  start > 0 and: [
						  stop := self
							          indexOf: aStop
							          in: aString
							          from: start
							          to: aString size.
						  stop > 0 ] ] whileTrue: [
					  stream nextPutAll: (aString copyFrom: position to: start - 1).
					  position := stop + aStop size ].
			  stream nextPutAll: (aString copyFrom: position to: aString size) ]
]

{ #category : 'quoting' }
JinjaText class >> hexadecimal: anInteger size: aSize prefix: aString on: aStream [

	aStream
		nextPutAll: aString;
		nextPutAll: ((anInteger printStringBase: 16) asLowercase padLeftTo: aSize with: $0)
]

{ #category : 'private' }
JinjaText class >> hiddenNames [

	^ HiddenNames ifNil: [
			  HiddenNames := ('class delattr dir doc eq format ge getattribute getstate gt hash init init_subclass le lt ne new reduce reduce_ex repr setattr sizeof str subclasshook abs add and bool call ceil class_getitem contains delitem dict divmod float floor floordiv get getformat getitem getnewargs globals html iadd iand imul index int invert ior isub iter ixor len lshift mod module mul neg next or pos pow radd rand rdivmod reversed rfloordiv rlshift rmod rmul ror round rpow rrshift rshift rsub rtruediv rxor self setitem slots sub truediv trunc weakref xor'
				                  substrings: ' ')
				                 collect: [ :each | String streamContents: [ :stream | stream << '__' << each << '__' ] ]
				                 as: Set ]
]

{ #category : 'searching' }
JinjaText class >> indexOf: aPart in: aString from: start to: stop [
	"Answer where the part first begins, or 0. All of it must be between the two indexes."

	| index |
	aPart isEmpty ifTrue: [
			^ start <= (stop + 1)
				  ifTrue: [ start ]
				  ifFalse: [ 0 ] ].
	(self isLong: aPart in: stop - start) ifTrue: [
			^ self
				  search: aPart
				  in: aString
				  from: start
				  to: stop
				  by: 1 ].
	index := aPart size = 1
		         ifTrue: [ aString indexOf: aPart first startingAt: start ifAbsent: [ 0 ] ]
		         ifFalse: [ aString findString: aPart startingAt: start ].
	^ (index > 0 and: [ index + aPart size - 1 <= stop ])
		  ifTrue: [ index ]
		  ifFalse: [ 0 ]
]

{ #category : 'searching' }
JinjaText class >> indexesOf: aPart in: aString limit: anInteger [
	"Answer where the part begins, up to so many times. The places do not overlap. A negative limit is none."

	| indexes index |
	indexes := OrderedCollection new.
	index := 1.
	[
		indexes size ~= anInteger and: [
				(index := self
					          indexOf: aPart
					          in: aString
					          from: index
					          to: aString size) > 0 ] ] whileTrue: [
			indexes addLast: index.
			index := index + (aPart size max: 1) ].
	^ indexes
]

{ #category : 'comparing' }
JinjaText class >> is: aString before: anotherString [
	"Compare by code points, as Python does."

	1 to: (aString size min: anotherString size) do: [ :index |
			| left right |
			left := (aString at: index) asInteger.
			right := (anotherString at: index) asInteger.
			left = right ifFalse: [ ^ left < right ] ].
	^ aString size < anotherString size
]

{ #category : 'testing' }
JinjaText class >> isHidden: aString [
	"Answer whether Python gives its values an attribute of this name that is not for templates."

	^ (aString beginsWith: '__') and: [ self hiddenNames includes: aString ]
]

{ #category : 'testing' }
JinjaText class >> isIdentifier: aString [

	^ aString isNotEmpty and: [
		  (JinjaUnicode isIdentifierStart: aString first) and: [ aString allSatisfy: [ :each | JinjaUnicode isIdentifierPart: each ] ] ]
]

{ #category : 'testing' }
JinjaText class >> isLineEnd: aCharacter [
	"Answer whether Python's str.splitlines() begins a new line after the character."

	| code |
	code := aCharacter asInteger.
	^ (code between: 10 and: 13) or: [ (code between: 28 and: 30) or: [ code = 133 or: [ code = 8232 or: [ code = 8233 ] ] ] ]
]

{ #category : 'searching' }
JinjaText class >> isLong: aPart in: aSize [
	"Answer whether comparing the part at each place could hold up the image: the primitive of a string does that, and nothing can stop it."

	^ aPart size > 1 and: [ aPart size * aSize > 10000000 ]
]

{ #category : 'testing' }
JinjaText class >> isNamePart: aCharacter [
	"Answer whether the character can be in the name of a variable. Python takes some there that are no letters."

	^ (self isWord: aCharacter) or: [ JinjaUnicode isIdentifierPart: aCharacter ]
]

{ #category : 'testing' }
JinjaText class >> isSpace: aCharacter [
	"Answer whether Python's str.isspace() is true."

	| code |
	code := aCharacter asInteger.
	code <= 32 ifTrue: [ ^ code = 32 or: [ (code between: 9 and: 13) or: [ code between: 28 and: 31 ] ] ].
	code < 128 ifTrue: [ ^ false ].
	^ (code between: 8192 and: 8202) or: [ #( 133 160 5760 8232 8233 8239 8287 12288 ) includes: code ]
]

{ #category : 'testing' }
JinjaText class >> isWord: aCharacter [
	"Answer whether the character matches \w in a regular expression of Python."

	^ aCharacter = $_ or: [ JinjaUnicode isAlphanumeric: aCharacter ]
]

{ #category : 'searching' }
JinjaText class >> lastIndexOf: aPart in: aString from: start to: stop [
	"Answer where the part last begins, or 0. All of it must be between the two indexes."

	(self isLong: aPart in: stop - start) ifTrue: [
			^ self
				  search: aPart
				  in: aString
				  from: stop
				  to: start
				  by: -1 ].
	stop - aPart size + 1 to: start by: -1 do: [ :index | (self does: aString have: aPart at: index) ifTrue: [ ^ index ] ].
	^ 0
]

{ #category : 'splitting' }
JinjaText class >> linesOf: aString withEnds: aBoolean [
	"Answer the lines, as Python's str.splitlines() does."

	| lines start index size |
	lines := OrderedCollection new.
	size := aString size.
	start := index := 1.
	[ index <= size ] whileTrue: [
			(self isLineEnd: (aString at: index)) ifTrue: [
					| stop |
					stop := index - 1.
					((aString at: index) = Character cr and: [ index < size and: [ (aString at: index + 1) = Character lf ] ]) ifTrue: [
						index := index + 1 ].
					lines addLast: (aString copyFrom: start to: (aBoolean
								  ifTrue: [ index ]
								  ifFalse: [ stop ])).
					start := index + 1 ].
			index := index + 1 ].
	start <= size ifTrue: [ lines addLast: (aString copyFrom: start to: size) ].
	^ lines asArray
]

{ #category : 'lines' }
JinjaText class >> newlinesIn: aString [
	"Answer how many line feeds the string has."

	^ aString occurrencesOf: Character lf
]

{ #category : 'lines' }
JinjaText class >> normalizeNewlines: aString as: newline [
	"Answer the string with each CR LF, CR and LF replaced."

	| input lf cr |
	lf := Character lf.
	cr := Character cr.
	((aString includes: cr) or: [ newline ~= lf asString and: [ aString includes: lf ] ]) ifFalse: [ ^ aString ].
	input := aString readStream.
	^ String streamContents: [ :output |
			  [ input atEnd ] whileFalse: [
					  | next |
					  next := input next.
					  (next = cr or: [ next = lf ])
						  ifTrue: [
								  next = cr ifTrue: [ input peekFor: lf ].
								  output nextPutAll: newline ]
						  ifFalse: [ output nextPut: next ] ] ]
]

{ #category : 'quoting' }
JinjaText class >> octalCharacterFrom: input first: aCharacter [

	| code |
	code := aCharacter digitValue.
	2 timesRepeat: [ (input atEnd not and: [ input peek between: $0 and: $7 ]) ifTrue: [ code := code * 8 + input next digitValue ] ].
	^ code asCharacter
]

{ #category : 'quoting' }
JinjaText class >> quote: aString [
	"Answer the string between quotes, as Python's repr() does."

	^ String streamContents: [ :stream | self quote: aString on: stream ]
]

{ #category : 'printing' }
JinjaText class >> quote: aString on: aStream [

	| quote |
	quote := ((aString includes: $') and: [ (aString includes: $") not ])
		         ifTrue: [ $" ]
		         ifFalse: [ $' ].
	aStream nextPut: quote.
	aString do: [ :each |
			(each = quote or: [ each = $\ ])
				ifTrue: [
						aStream
							nextPut: $\;
							nextPut: each ]
				ifFalse: [
						(JinjaUnicode isPrintable: each)
							ifTrue: [ aStream nextPut: each ]
							ifFalse: [ self escape: each on: aStream ] ] ].
	aStream nextPut: quote
]

{ #category : 'escaping' }
JinjaText class >> replace: aCharacterSet in: aString with: aBlock [
	"Answer the string itself when none of the characters is in it. The block writes what stands for a character on a stream."

	(aString indexOfAnyOf: aCharacterSet startingAt: 1) = 0 ifTrue: [ ^ aString ].
	^ String new: aString size + 16 streamContents: [ :stream |
			  self
				  write: aString
				  on: stream
				  replacing: aCharacterSet
				  with: aBlock ]
]

{ #category : 'searching' }
JinjaText class >> search: aPart in: aString from: start to: stop by: aStep [
	"Answer where the part begins, or 0, and look at each character of the string once (Knuth, Morris and Pratt). A step of -1 goes from the end to the beginning."

	| size origin borders matched |
	size := aPart size.
	origin := aStep = 1
		          ifTrue: [ 0 ]
		          ifFalse: [ size + 1 ].
	borders := self bordersOf: aPart from: origin by: aStep.
	matched := 0.
	start to: stop by: aStep do: [ :index |
			| character |
			character := aString at: index.
			[ matched > 0 and: [ (aPart at: (matched + 1) * aStep + origin) ~= character ] ] whileTrue: [ matched := borders at: matched ].
			(aPart at: (matched + 1) * aStep + origin) = character ifTrue: [ matched := matched + 1 ].
			matched = size ifTrue: [
					^ aStep = 1
						  ifTrue: [ index - size + 1 ]
						  ifFalse: [ index ] ] ].
	^ 0
]

{ #category : 'escaping' }
JinjaText class >> specialCharacters [

	^ SpecialCharacters ifNil: [ SpecialCharacters := CharacterSet newFrom: '&<>''"' ]
]

{ #category : 'splitting' }
JinjaText class >> split: aString by: aSeparatorOrNil limit: anInteger [
	"Answer the parts, as Python's str.split() does. A negative limit is none."

	| parts start |
	aSeparatorOrNil ifNil: [ ^ self splitWords: aString limit: anInteger ].
	parts := OrderedCollection new.
	start := 1.
	(self indexesOf: aSeparatorOrNil in: aString limit: anInteger) do: [ :index |
			parts addLast: (aString copyFrom: start to: index - 1).
			start := index + aSeparatorOrNil size ].
	parts addLast: (aString copyFrom: start to: aString size).
	^ parts asArray
]

{ #category : 'splitting' }
JinjaText class >> splitBack: aString by: aSeparatorOrNil limit: anInteger [
	"Answer the parts, as Python's str.rsplit() does."

	| parts stop index |
	aSeparatorOrNil ifNil: [ ^ self splitWordsBack: aString limit: anInteger ].
	parts := OrderedCollection new.
	stop := aString size.
	[
		parts size ~= anInteger and: [
				(index := self
					          lastIndexOf: aSeparatorOrNil
					          in: aString
					          from: 1
					          to: stop) > 0 ] ] whileTrue: [
			parts addFirst: (aString copyFrom: index + aSeparatorOrNil size to: stop).
			stop := index - 1 ].
	parts addFirst: (aString copyFrom: 1 to: stop).
	^ parts asArray
]

{ #category : 'splitting' }
JinjaText class >> splitWords: aString limit: anInteger [

	| parts start stop size |
	parts := OrderedCollection new.
	size := aString size.
	start := 1.
	[
		[ start <= size and: [ self isSpace: (aString at: start) ] ] whileTrue: [ start := start + 1 ].
		start <= size ] whileTrue: [
			parts size = anInteger
				ifTrue: [ stop := size + 1 ]
				ifFalse: [
						stop := start.
						[ stop <= size and: [ (self isSpace: (aString at: stop)) not ] ] whileTrue: [ stop := stop + 1 ] ].
			parts addLast: (aString copyFrom: start to: stop - 1).
			start := stop ].
	^ parts asArray
]

{ #category : 'splitting' }
JinjaText class >> splitWordsBack: aString limit: anInteger [

	| parts start stop |
	parts := OrderedCollection new.
	stop := aString size.
	[
		[ stop >= 1 and: [ self isSpace: (aString at: stop) ] ] whileTrue: [ stop := stop - 1 ].
		stop >= 1 ] whileTrue: [
			parts size = anInteger
				ifTrue: [ start := 0 ]
				ifFalse: [
						start := stop.
						[ start >= 1 and: [ (self isSpace: (aString at: start)) not ] ] whileTrue: [ start := start - 1 ] ].
			parts addFirst: (aString copyFrom: start + 1 to: stop).
			stop := start ].
	^ parts asArray
]

{ #category : 'values' }
JinjaText class >> strip: aString [

	^ self
		  strip: aString
		  of: nil
		  left: true
		  right: true
]

{ #category : 'values' }
JinjaText class >> strip: aString of: charactersOrNil left: isLeft right: isRight [
	"Answer the string without the characters at its ends, which are spaces when they are nil."

	| start stop test |
	test := charactersOrNil ifNil: [ [ :each | self isSpace: each ] ] ifNotNil: [ [ :each | charactersOrNil includes: each ] ].
	start := 1.
	stop := aString size.
	isLeft ifTrue: [ [ start <= stop and: [ test value: (aString at: start) ] ] whileTrue: [ start := start + 1 ] ].
	isRight ifTrue: [ [ start <= stop and: [ test value: (aString at: stop) ] ] whileTrue: [ stop := stop - 1 ] ].
	^ aString copyFrom: start to: stop
]

{ #category : 'values' }
JinjaText class >> stripTags: aString in: aRun [
	"Answer the text of a piece of HTML, with one space between its words. A comment cut out can leave the marks of another one."

	| text size |
	text := aString.
	[
		aRun tick.
		size := text size.
		text := self from: text cut: '<!--' to: '-->'.
		text size < size ] whileTrue.
	text := self from: text cut: '<' to: '>'.
	^ JinjaEntities unescape: (' ' join: (self splitWords: text limit: -1))
]

{ #category : 'quoting' }
JinjaText class >> unescape: aString [
	"Answer what a string literal of Python with this text holds. Signal an Error that says what is wrong with an escape."

	| input |
	(aString includes: $\) ifFalse: [ ^ aString ].
	input := aString readStream.
	^ String streamContents: [ :output |
			  [ input atEnd ] whileFalse: [
					  | next |
					  next := input next.
					  next = $\
						  ifTrue: [ self unescapeFrom: input on: output ]
						  ifFalse: [ output nextPut: next ] ] ]
]

{ #category : 'quoting' }
JinjaText class >> unescapeFrom: input on: output [

	| next index |
	input atEnd ifTrue: [ ^ self error: '\ at end of string' ].
	next := input next.
	next = Character lf ifTrue: [ ^ self ].
	next = $x ifTrue: [ ^ output nextPut: (self characterFrom: input size: 2 name: '\xXX') ].
	next = $u ifTrue: [ ^ output nextPut: (self characterFrom: input size: 4 name: '\uXXXX') ].
	next = $U ifTrue: [ ^ output nextPut: (self characterFrom: input size: 8 name: '\UXXXXXXXX') ].
	next = $N ifTrue: [ ^ self error: 'the escape \N{...} for the name of a character is not supported' ].
	(next between: $0 and: $7) ifTrue: [ ^ output nextPut: (self octalCharacterFrom: input first: next) ].
	index := '\''"abfnrtv' indexOf: next.
	index = 0 ifTrue: [
			^ output
				  nextPut: $\;
				  nextPut: next ].
	output nextPut: (#( 92 39 34 7 8 12 10 13 9 11 ) at: index) asCharacter
]

{ #category : 'escaping' }
JinjaText class >> write: aString on: aStream replacing: aCharacterSet with: aBlock [
	"Characters that stay are written together: that is much faster than one by one."

	| start next |
	start := 1.
	[ (next := aString indexOfAnyOf: aCharacterSet startingAt: start) = 0 ] whileFalse: [
			aStream next: next - start putAll: aString startingAt: start.
			aBlock value: (aString at: next) value: aStream.
			start := next + 1 ].
	aStream next: aString size - start + 1 putAll: aString startingAt: start
]
