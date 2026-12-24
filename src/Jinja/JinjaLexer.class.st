"
I cut a template into tokens, one at a time: `next` answers the next one, and a token of type #eof at the end.

I follow the lexer of Jinja 3.1.6, also in what happens to the space around the tags. Outside of a tag my `mode` is nil. In a tag it says which mark ends it: #variable, #block or #lineStatement.

```smalltalk
(JinjaLexer on: 'a {{ b }}') tokens size. ""5""
```
"
Class {
	#name : 'JinjaLexer',
	#superclass : 'Object',
	#instVars : [
		'syntax',
		'source',
		'templateName',
		'openers',
		'openingCharacters',
		'position',
		'lineNumber',
		'mode',
		'brackets',
		'pending',
		'lastLine'
	],
	#classVars : [
		'Operators'
	],
	#category : 'Jinja-Reading',
	#package : 'Jinja',
	#tag : 'Reading'
}

{ #category : 'class initialization' }
JinjaLexer class >> initialize [
	"The longest first, as they are tried in this order."

	Operators := #( #'//' #'**' #'==' #'!=' #'>=' #'<=' #+ #- #/ #* #% #~ #'[' #']' #'(' #')' #'{' #'}' #> #< #= #'.' #':' #| #, #';' )
]

{ #category : 'instance creation' }
JinjaLexer class >> on: aString [

	^ self on: aString syntax: JinjaSyntax new name: nil
]

{ #category : 'instance creation' }
JinjaLexer class >> on: aString syntax: aSyntax name: aNameOrNil [

	^ self new setSource: aString syntax: aSyntax name: aNameOrNil
]

{ #category : 'data' }
JinjaLexer >> add: aSymbol value: anObject [

	pending add: (JinjaToken
			 type: aSymbol
			 value: anObject
			 lineNumber: lineNumber
			 position: position)
]

{ #category : 'data' }
JinjaLexer >> addData: aString at: anIndex [

	aString ifEmpty: [ ^ self ].
	pending add: (JinjaToken
			 type: #data
			 value: (JinjaText normalizeNewlines: aString as: syntax newlineSequence)
			 lineNumber: lineNumber
			 position: anIndex)
]

{ #category : 'data' }
JinjaLexer >> addDataFrom: anIndex before: aMark [
	"Add the text before a mark, without the space that the mark takes away."

	| text |
	text := source copyFrom: anIndex to: aMark start - 1.
	self addData: (self strip: text from: anIndex before: aMark) at: anIndex.
	lineNumber := lineNumber + (JinjaText newlinesIn: text)
]

{ #category : 'reading numbers' }
JinjaLexer >> addFloatTo: anIndex [

	self add: #float value: (JinjaFloats read: ((source copyFrom: position to: anIndex - 1) copyWithout: $_)).
	position := anIndex
]

{ #category : 'reading numbers' }
JinjaLexer >> addIntegerFrom: start to: stop base: base [

	self add: #integer value: (JinjaNumberText digitsIn: ((source copyFrom: start to: stop - 1) copyWithout: $_) base: base).
	position := stop
]

{ #category : 'reading tags' }
JinjaLexer >> advanceTo: anIndex [

	position to: anIndex - 1 do: [ :i | (source at: i) = Character lf ifTrue: [ lineNumber := lineNumber + 1 ] ].
	position := anIndex
]

{ #category : 'marks' }
JinjaLexer >> after: aString at: anIndex [
	"Answer the index after the string when the source has it at the index, else nil."

	| size |
	size := aString size.
	anIndex + size - 1 > source size ifTrue: [ ^ nil ].
	1 to: size do: [ :i | (source at: anIndex + i - 1) = (aString at: i) ifFalse: [ ^ nil ] ].
	^ anIndex + size
]

{ #category : 'reading tags' }
JinjaLexer >> balance: anOperator [
	"Keep track of the brackets, as the end of a tag does not count inside of them."

	| index expected |
	index := #( #'(' #'[' #'{' ) indexOf: anOperator.
	index > 0 ifTrue: [ ^ brackets addLast: (#( #')' #']' #'}' ) at: index) ].
	(#( #')' #']' #'}' ) includes: anOperator) ifFalse: [ ^ self ].
	brackets ifEmpty: [ self error: ('unexpected ''{1}''' format: { anOperator }) ].
	expected := brackets removeLast.
	expected = anOperator ifFalse: [
			self error: ('unexpected ''{1}'', expected ''{2}''' format: {
						 anOperator.
						 expected }) ]
]

{ #category : 'marks' }
JinjaLexer >> endOf: aString at: anIndex plus: aBoolean [
	"Answer the index after the mark that closes a tag, with the space that it takes along, or nil when it is not there. A minus before the mark takes all the space. A plus keeps the newline that `trimBlocks` would take, where the mark can have one."

	| index |
	anIndex > source size ifTrue: [ ^ nil ].
	(aBoolean and: [ (source at: anIndex) = $+ ]) ifTrue: [ (self after: aString at: anIndex + 1) ifNotNil: [ :stop | ^ stop ] ].
	(source at: anIndex) = $- ifTrue: [ (self after: aString at: anIndex + 1) ifNotNil: [ :stop | ^ self skipSpaceFrom: stop ] ].
	index := self after: aString at: anIndex.
	index ifNil: [ ^ nil ].
	^ (aBoolean and: [ syntax trimBlocks and: [ index <= source size and: [ (source at: index) = Character lf ] ] ])
		  ifTrue: [ index + 1 ]
		  ifFalse: [ index ]
]

{ #category : 'reading numbers' }
JinjaLexer >> endOfFloat [
	"Answer the index after the float that starts here, or nil when there is none: a float has a fraction or an exponent, and does not follow a dot."

	| stop fraction exponent |
	(position > 1 and: [ (source at: position - 1) = $. ]) ifTrue: [ ^ nil ].
	stop := self skipDecimalsFrom: position.
	fraction := (self after: '.' at: stop) ifNotNil: [ :next | (self isDigitAt: next) ifTrue: [ self skipDecimalsFrom: next ] ].
	exponent := self exponentFrom: (fraction ifNil: [ stop ]).
	^ exponent ifNil: [ fraction ]
]

{ #category : 'reading tags' }
JinjaLexer >> endOfLineStatement [
	"A line statement ends after the last newline of the space that follows it."

	| stop |
	stop := self skipSpaceFrom: position.
	stop > source size ifTrue: [ ^ stop ].
	stop - 1 to: position by: -1 do: [ :i | (source at: i) = Character lf ifTrue: [ ^ i + 1 ] ].
	^ nil
]

{ #category : 'marks' }
JinjaLexer >> endOfOpener: anAssociation at: anIndex [
	"Answer the index after the mark, or nil when it is not there. The marks of lines take the space before them."

	| index |
	index := anIndex.
	anAssociation key = #lineStatement ifTrue: [
			(self isLineStart: anIndex) ifFalse: [ ^ nil ].
			[ index <= source size and: [ #( 32 9 11 ) includes: (source at: index) asInteger ] ] whileTrue: [ index := index + 1 ] ].
	anAssociation key = #lineComment ifTrue: [
			((self isLineStart: anIndex) or: [ (JinjaText isSpace: (source at: anIndex - 1)) not ]) ifFalse: [ ^ nil ].
			[ index <= source size and: [ (source at: index) ~= Character lf and: [ JinjaText isSpace: (source at: index) ] ] ] whileTrue: [
				index := index + 1 ] ].
	^ self after: anAssociation value at: index
]

{ #category : 'marks' }
JinjaLexer >> endOfRawAt: anIndex [

	^ self markOf: #endraw at: anIndex keepingNewline: true
]

{ #category : 'reading tags' }
JinjaLexer >> endOfTag [

	mode = #variable ifTrue: [ ^ self endOf: syntax variableEnd at: position plus: false ].
	mode = #block ifTrue: [ ^ self endOf: syntax blockEnd at: position plus: true ].
	^ self endOfLineStatement
]

{ #category : 'error handling' }
JinjaLexer >> error: aString [

	JinjaSyntaxError
		signal: aString
		line: lineNumber
		template: templateName
		source: source
]

{ #category : 'reading numbers' }
JinjaLexer >> exponentFrom: anIndex [

	| index |
	(anIndex <= source size and: [ (source at: anIndex) asLowercase = $e ]) ifFalse: [ ^ nil ].
	index := anIndex + 1.
	(self signAt: index) ifNotNil: [ index := index + 1 ].
	^ (self isDigitAt: index) ifTrue: [ self skipDecimalsFrom: index ]
]

{ #category : 'reading numbers' }
JinjaLexer >> isDigitAt: anIndex [

	^ anIndex <= source size and: [ (source at: anIndex) between: $0 and: $9 ]
]

{ #category : 'marks' }
JinjaLexer >> isLineStart: anIndex [

	^ anIndex = 1 or: [ (source at: anIndex - 1) = Character lf ]
]

{ #category : 'marks' }
JinjaLexer >> markAt: anIndex [

	(self rawMarkAt: anIndex) ifNotNil: [ :mark | ^ mark ].
	openers do: [ :each |
			(self endOfOpener: each at: anIndex) ifNotNil: [ :stop |
					| sign |
					sign := self signAt: stop.
					^ JinjaMark
						  kind: each key
						  start: anIndex
						  stop: (sign ifNil: [ stop - 1 ] ifNotNil: [ stop ])
						  sign: sign ] ].
	^ nil
]

{ #category : 'marks' }
JinjaLexer >> markOf: aSymbol at: anIndex keepingNewline: aBoolean [
	"Answer the mark of a whole tag that has only a name, or nil when it is not there."

	| index sign |
	index := self after: syntax blockStart at: anIndex.
	index ifNil: [ ^ nil ].
	(sign := self signAt: index) ifNotNil: [ index := index + 1 ].
	index := self after: aSymbol at: (self skipSpaceFrom: index).
	index ifNil: [ ^ nil ].
	index := self endOf: syntax blockEnd at: (self skipSpaceFrom: index) plus: aBoolean.
	index ifNil: [ ^ nil ].
	^ JinjaMark
		  kind: aSymbol
		  start: anIndex
		  stop: index - 1
		  sign: sign
]

{ #category : 'reading' }
JinjaLexer >> next [

	| token |
	[ pending isEmpty ] whileTrue: [ self readMore ].
	token := pending removeFirst.
	lastLine := token lineNumber.
	^ token
]

{ #category : 'marks' }
JinjaLexer >> nextCandidateFrom: anIndex [

	| index |
	syntax hasLinePrefix ifTrue: [ ^ anIndex ].
	openingCharacters size = 1 ifTrue: [ ^ source indexOf: openingCharacters first startingAt: anIndex ifAbsent: [ source size + 1 ] ].
	index := anIndex.
	[ index <= source size and: [ (openingCharacters includes: (source at: index)) not ] ] whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : 'marks' }
JinjaLexer >> nextMark [
	"Answer the next mark that opens something, or nil."

	| index mark |
	index := position.
	[ (index := self nextCandidateFrom: index) <= source size ] whileTrue: [
			(mark := self markAt: index) ifNotNil: [ ^ mark ].
			index := index + 1 ].
	^ nil
]

{ #category : 'reading' }
JinjaLexer >> open: aMark [

	aMark kind = #comment ifTrue: [ ^ self skipComment ].
	aMark kind = #lineComment ifTrue: [ ^ self skipLineComment ].
	aMark kind = #raw ifTrue: [
			lineNumber := lineNumber + (JinjaText newlinesIn: (source copyFrom: aMark start to: aMark stop)).
			^ self readRaw ].
	mode := aMark kind.
	pending add: (JinjaToken
			 type: (mode = #variable
					  ifTrue: [ #variableBegin ]
					  ifFalse: [ #blockBegin ])
			 value: nil
			 lineNumber: lineNumber
			 position: aMark start)
]

{ #category : 'marks' }
JinjaLexer >> rawMarkAt: anIndex [
	"Answer the mark of a raw block, which ends with its tag, or nil."

	^ self markOf: #raw at: anIndex keepingNewline: false
]

{ #category : 'reading' }
JinjaLexer >> readData [
	"Read the text up to the next mark, and the mark."

	| start mark |
	start := position.
	mark := self nextMark.
	mark ifNil: [
			self addData: (source copyFrom: start to: source size) at: start.
			lineNumber := lineNumber + (JinjaText newlinesIn: (source copyFrom: start to: source size)).
			^ position := source size + 1 ].
	self addDataFrom: start before: mark.
	position := mark stop + 1.
	self open: mark
]

{ #category : 'reading' }
JinjaLexer >> readEnd [
	"Jinja gives the end of the template the line of the token before."

	pending add: (JinjaToken
			 type: #eof
			 value: nil
			 lineNumber: (lastLine ifNil: [ 1 ])
			 position: position)
]

{ #category : 'reading tags' }
JinjaLexer >> readEndOfTag [
	"Read the mark that ends the tag and answer true, or answer false when it is not here."

	| stop |
	stop := self endOfTag.
	stop ifNil: [ ^ false ].
	self
		add: (mode = #variable
				 ifTrue: [ #variableEnd ]
				 ifFalse: [ #blockEnd ])
		value: nil.
	mode := nil.
	self advanceTo: stop.
	^ true
]

{ #category : 'reading' }
JinjaLexer >> readInTag [

	| character |
	(brackets isEmpty and: [ self readEndOfTag ]) ifTrue: [ ^ self ].
	character := source at: position.
	(JinjaText isSpace: character) ifTrue: [ ^ self advanceTo: (self skipSpaceFrom: position) ].
	(self isDigitAt: position) ifTrue: [ ^ self readNumber ].
	(JinjaText isNamePart: character) ifTrue: [ ^ self readName ].
	((character = $' or: [ character = $" ]) and: [ self readString ]) ifTrue: [ ^ self ].
	self readOperator
]

{ #category : 'reading' }
JinjaLexer >> readMore [
	"The end of the template also ends a line statement."

	position > source size ifTrue: [
			^ (mode = #lineStatement and: [ brackets isEmpty ])
				  ifTrue: [ self readEndOfTag ]
				  ifFalse: [ self readEnd ] ].
	mode ifNil: [ self readData ] ifNotNil: [ self readInTag ]
]

{ #category : 'reading' }
JinjaLexer >> readName [

	| stop name |
	stop := position.
	[ stop <= source size and: [ JinjaText isNamePart: (source at: stop) ] ] whileTrue: [ stop := stop + 1 ].
	name := source copyFrom: position to: stop - 1.
	(JinjaText isIdentifier: name) ifFalse: [ self error: 'Invalid character in identifier' ].
	self add: #name value: name.
	position := stop
]

{ #category : 'reading numbers' }
JinjaLexer >> readNumber [

	| stop |
	self endOfFloat ifNotNil: [ :end | ^ self addFloatTo: end ].
	(source at: position) = $0 ifFalse: [
			stop := self skipDigitsOfBase: 10 from: position.
			^ self addIntegerFrom: position to: stop base: 10 ].
	position < source size ifTrue: [
			#( $x 16 $o 8 $b 2 ) pairsDo: [ :letter :base |
					(source at: position + 1) asLowercase = letter ifTrue: [
							stop := self skipDigitsOfBase: base from: position + 2.
							stop > (position + 2) ifTrue: [ ^ self addIntegerFrom: position + 2 to: stop base: base ] ] ] ].
	stop := position + 1.
	[ (self after: '0' at: stop) isNotNil or: [ (self after: '_0' at: stop) isNotNil ] ] whileTrue: [
			stop := stop + ((source at: stop) = $0
				         ifTrue: [ 1 ]
				         ifFalse: [ 2 ]) ].
	self addIntegerFrom: position to: stop base: 10
]

{ #category : 'reading tags' }
JinjaLexer >> readOperator [

	Operators do: [ :each |
			(self after: each at: position) ifNotNil: [ :stop |
					self balance: each.
					self add: each value: each.
					^ position := stop ] ].
	self error: (String streamContents: [ :stream |
				 stream nextPutAll: 'unexpected char '.
				 JinjaText quote: (source at: position) asString on: stream.
				 stream
					 nextPutAll: ' at ';
					 print: position - 1 ])
]

{ #category : 'reading' }
JinjaLexer >> readRaw [

	| start index mark |
	position > source size ifTrue: [ ^ self ].
	start := position.
	index := position.
	[ index <= source size and: [ (mark := self endOfRawAt: index) isNil ] ] whileTrue: [
		index := source indexOfSubCollection: syntax blockStart startingAt: index + 1 ifAbsent: [ source size + 1 ] ].
	mark ifNil: [ ^ self error: 'Missing end of raw directive' ].
	self addDataFrom: start before: mark.
	lineNumber := lineNumber + (JinjaText newlinesIn: (source copyFrom: mark start to: mark stop)).
	position := mark stop + 1
]

{ #category : 'reading tags' }
JinjaLexer >> readString [
	"Read a string and answer true, or answer false when it has no end."

	| quote stop text |
	quote := source at: position.
	stop := position + 1.
	[ stop <= source size and: [ (source at: stop) ~= quote ] ] whileTrue: [
			stop := stop + ((source at: stop) = $\
				         ifTrue: [ 2 ]
				         ifFalse: [ 1 ]) ].
	stop > source size ifTrue: [ ^ false ].
	text := JinjaText normalizeNewlines: (source copyFrom: position + 1 to: stop - 1) as: syntax newlineSequence.
	self add: #string value: ([ JinjaText unescape: text ]
			 on: Error
			 do: [ :error | self error: error messageText ]).
	self advanceTo: stop + 1.
	^ true
]

{ #category : 'initialization' }
JinjaLexer >> setSource: aString syntax: aSyntax name: aNameOrNil [

	syntax := aSyntax.
	templateName := aNameOrNil.
	source := JinjaText normalizeNewlines: aString as: String lf.
	(syntax keepTrailingNewline not and: [ source endsWith: String lf ]) ifTrue: [ source := source allButLast ].
	openers := syntax openers.
	openingCharacters := (openers collect: [ :each | each value first ] as: Set) asArray.
	position := 1.
	lineNumber := 1.
	brackets := OrderedCollection new.
	pending := OrderedCollection new
]

{ #category : 'marks' }
JinjaLexer >> signAt: anIndex [

	anIndex > source size ifTrue: [ ^ nil ].
	^ ('-+' includes: (source at: anIndex)) ifTrue: [ source at: anIndex ]
]

{ #category : 'reading' }
JinjaLexer >> skipComment [

	| stop index |
	position > source size ifTrue: [ ^ self ].
	index := position.
	[ index <= source size and: [ (stop := self endOf: syntax commentEnd at: index plus: true) isNil ] ] whileTrue: [
		index := index + 1 ].
	stop ifNil: [ ^ self error: 'Missing end of comment tag' ].
	lineNumber := lineNumber + (JinjaText newlinesIn: (source copyFrom: position to: stop - 1)).
	position := stop
]

{ #category : 'reading numbers' }
JinjaLexer >> skipDecimalsFrom: anIndex [
	"Skip digits, with single underscores between them."

	| index |
	index := anIndex.
	[
		(self isDigitAt: index) or: [
				index > anIndex and: [
					(self after: '_' at: index) isNotNil and: [ (self isDigitAt: index - 1) and: [ self isDigitAt: index + 1 ] ] ] ] ]
		whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : 'reading numbers' }
JinjaLexer >> skipDigitsOfBase: base from: anIndex [

	| index |
	index := anIndex.
	[
		| next |
		next := (self after: '_' at: index) ifNil: [ index ].
		next <= source size and: [
			(source at: next) asInteger < 128 and: [ (source at: next) asUppercase digitValue between: 0 and: base - 1 ] ] ] whileTrue: [
		index := ((self after: '_' at: index) ifNil: [ index ]) + 1 ].
	^ index
]

{ #category : 'reading' }
JinjaLexer >> skipLineComment [
	"Leave the newline: it is part of the text that follows."

	position := source indexOf: Character lf startingAt: position ifAbsent: [ source size + 1 ]
]

{ #category : 'marks' }
JinjaLexer >> skipSpaceFrom: anIndex [

	| index |
	index := anIndex.
	[ index <= source size and: [ JinjaText isSpace: (source at: index) ] ] whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : 'accessing' }
JinjaLexer >> source [
	"Answer the template as I read it, each new line being a line feed."

	^ source
]

{ #category : 'initialization' }
JinjaLexer >> startInExpression [
	"Read an expression that stands alone, with no mark around it."

	mode := #variable
]

{ #category : 'data' }
JinjaLexer >> strip: aString from: anIndex before: aMark [

	| start |
	aMark sign = $- ifTrue: [ ^ aString copyFrom: 1 to: (aString findLast: [ :each | (JinjaText isSpace: each) not ]) ].
	(aMark sign isNil and: [ syntax lstripBlocks and: [ aMark kind ~= #variable ] ]) ifFalse: [ ^ aString ].
	start := aString lastIndexOf: Character lf.
	(start > 0 or: [ self isLineStart: anIndex ]) ifFalse: [ ^ aString ].
	start + 1 to: aString size do: [ :i | (JinjaText isSpace: (aString at: i)) ifFalse: [ ^ aString ] ].
	^ aString copyFrom: 1 to: start
]

{ #category : 'accessing' }
JinjaLexer >> tokens [
	"Answer all the tokens that are left, the end included."

	| tokens |
	tokens := OrderedCollection new.
	[ (tokens add: self next) isEnd ] whileFalse.
	^ tokens
]
