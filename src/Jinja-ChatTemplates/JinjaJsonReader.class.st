"
I read JSON for templates. Unlike `STONJSON`, I keep the order of the names in a dictionary, because a template writes them in that order, and I keep `1.0` a float, because it is not written like `1`.

```smalltalk
(JinjaJsonReader read: '{""b"": 1.0, ""a"": [true, null]}') associations
	""{'b'->1.0. 'a'->#(true nil)}""
```
"
Class {
	#name : 'JinjaJsonReader',
	#superclass : 'Object',
	#instVars : [
		'stream'
	],
	#category : 'Jinja-ChatTemplates-Conversations',
	#package : 'Jinja-ChatTemplates',
	#tag : 'Conversations'
}

{ #category : 'reading' }
JinjaJsonReader class >> read: aString [

	^ self new read: aString
]

{ #category : 'reading' }
JinjaJsonReader class >> readFile: aFileReference [

	^ self read: (aFileReference readStreamDo: [ :stream | stream upToEnd ])
]

{ #category : 'private' }
JinjaJsonReader >> expect: aCharacter [

	self skipSpaces.
	(stream peekFor: aCharacter) ifFalse: [ self fail: 'expected ' , (JinjaText quote: aCharacter asString) ]
]

{ #category : 'private' }
JinjaJsonReader >> fail: aString [

	JinjaValueError signal: ('this is no JSON: {1} at character {2}' format: {
				 aString.
				 (stream position + 1) })
]

{ #category : 'private' }
JinjaJsonReader >> goOver: aString [

	| position |
	position := stream position.
	(stream next: aString size) = aString ifTrue: [ ^ true ].
	stream position: position.
	^ false
]

{ #category : 'reading' }
JinjaJsonReader >> read: aString [

	| value |
	stream := aString readStream.
	value := self readValue.
	self skipSpaces.
	stream atEnd ifFalse: [ self fail: 'expected the end' ].
	^ value
]

{ #category : 'reading' }
JinjaJsonReader >> readArray [

	| elements |
	elements := OrderedCollection new.
	self readUntil: $] each: [ elements add: self readValue ].
	^ elements asArray
]

{ #category : 'private' }
JinjaJsonReader >> readCode [
	"A character over U+FFFF is written as two codes."

	| high low position |
	high := self readHexadecimal.
	(high between: 16rD800 and: 16rDBFF) ifFalse: [ ^ high asCharacter ].
	position := stream position.
	((stream peekFor: $\) and: [ stream peekFor: $u ]) ifTrue: [
			low := self readHexadecimal.
			(low between: 16rDC00 and: 16rDFFF) ifTrue: [ ^ ((high - 16rD800) * 1024 + (low - 16rDC00) + 16r10000) asCharacter ] ].
	stream position: position.
	^ high asCharacter
]

{ #category : 'reading' }
JinjaJsonReader >> readDictionary [

	| dictionary |
	dictionary := OrderedDictionary new.
	self readUntil: $} each: [
			| key |
			self skipSpaces.
			key := self readString.
			self expect: $:.
			dictionary at: key put: self readValue ].
	^ dictionary
]

{ #category : 'private' }
JinjaJsonReader >> readEscape [

	| next index |
	next := stream next.
	next = $u ifTrue: [ ^ self readCode ].
	index := '"\/bfnrt' indexOf: next.
	index = 0 ifTrue: [ self fail: 'expected a character that can follow a backslash' ].
	^ (#( 34 92 47 8 12 10 13 9 ) at: index) asCharacter
]

{ #category : 'private' }
JinjaJsonReader >> readHexadecimal [

	^ (1 to: 4) inject: 0 into: [ :sum :index |
			  | digit |
			  digit := stream next ifNil: [ -1 ] ifNotNil: [ :next | next asUppercase digitValue ].
			  (digit between: 0 and: 15) ifFalse: [ self fail: 'expected four hexadecimal digits' ].
			  sum * 16 + digit ]
]

{ #category : 'reading' }
JinjaJsonReader >> readNumber [
	"A number with a point or an exponent is a float, as in Python."

	| text |
	text := String streamContents: [ :digits |
		        [ stream atEnd not and: [ '+-.eE0123456789' includes: stream peek ] ] whileTrue: [ digits nextPut: stream next ] ].
	(text matchesRegex: '-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][+-]?[0-9]+)?') ifFalse: [ self fail: 'expected a number' ].
	(text allSatisfy: [ :each | each isDigit or: [ each = $- ] ]) ifTrue: [ ^ text asInteger ].
	^ JinjaFloats read: text
]

{ #category : 'reading' }
JinjaJsonReader >> readString [

	self expect: $".
	^ String streamContents: [ :text |
			  | next |
			  [ (next := stream next) = $" ] whileFalse: [
					  (next isNil or: [ next asInteger < 32 ]) ifTrue: [ self fail: 'expected the end of a string' ].
					  text nextPut: (next = $\
							   ifTrue: [ self readEscape ]
							   ifFalse: [ next ]) ] ]
]

{ #category : 'private' }
JinjaJsonReader >> readUntil: aCharacter each: aBlock [
	"Go over the opening bracket, the elements with commas between them, and the closing bracket."

	stream next.
	self skipSpaces.
	(stream peekFor: aCharacter) ifTrue: [ ^ self ].
	[
		aBlock value.
		self skipSpaces.
		stream peekFor: aCharacter ] whileFalse: [ self expect: $, ]
]

{ #category : 'reading' }
JinjaJsonReader >> readValue [

	| next |
	self skipSpaces.
	next := stream peek.
	next = ${ ifTrue: [ ^ self readDictionary ].
	next = $[ ifTrue: [ ^ self readArray ].
	next = $" ifTrue: [ ^ self readString ].
	(next = $- or: [ next isNotNil and: [ next between: $0 and: $9 ] ]) ifTrue: [ ^ self readNumber ].
	^ self readWord
]

{ #category : 'reading' }
JinjaJsonReader >> readWord [

	#( 'true' true 'false' false 'null' nil ) pairsDo: [ :word :value | (self goOver: word) ifTrue: [ ^ value ] ].
	^ self fail: 'expected a value'
]

{ #category : 'private' }
JinjaJsonReader >> skipSpaces [

	[ stream atEnd not and: [ #( 32 9 10 13 ) includes: stream peek asInteger ] ] whileTrue: [ stream next ]
]
