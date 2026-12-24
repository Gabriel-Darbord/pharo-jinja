"
I write a value as JSON, character by character as `json.dumps` of Python does.

- `indent:` takes a number of spaces or a string, and puts each element on a line of its own.
- `sortsKeys:` sorts the keys of dictionaries.
- `isAscii:` writes every other character as `\u....`.
"
Class {
	#name : 'JinjaJsonWriter',
	#superclass : 'Object',
	#instVars : [
		'run',
		'stream',
		'indent',
		'itemSeparator',
		'keySeparator',
		'sortsKeys',
		'isAscii',
		'open'
	],
	#classVars : [
		'AsciiEscapes',
		'Escapes',
		'UnsafeCharacters'
	],
	#category : 'Jinja-Filters',
	#package : 'Jinja',
	#tag : 'Filters'
}

{ #category : 'accessing' }
JinjaJsonWriter class >> escapes: isAscii [
	"The characters that a string of JSON can not hold as they are."

	Escapes ifNil: [
			Escapes := CharacterSet new.
			0 to: 31 do: [ :code | Escapes add: (Character value: code) ].
			Escapes addAll: '"\'.
			AsciiEscapes := (CharacterSet newFrom: (((32 to: 126) collect: [ :code | Character value: code ]) copyWithoutAll: '"\'))
				                complement ].
	^ isAscii
		  ifTrue: [ AsciiEscapes ]
		  ifFalse: [ Escapes ]
]

{ #category : 'instance creation' }
JinjaJsonWriter class >> in: aRun [

	^ self new setRun: aRun
]

{ #category : 'accessing' }
JinjaJsonWriter class >> unsafeCharacters [
	"The characters that the filter tojson does not leave in a page."

	^ UnsafeCharacters ifNil: [ UnsafeCharacters := CharacterSet newFrom: '<>&''' ]
]

{ #category : 'accessing' }
JinjaJsonWriter >> indent: aValue [
	"Take a number of spaces, a string, or nil for one line."

	indent := aValue.
	aValue ifNotNil: [ itemSeparator := ',' ]
]

{ #category : 'accessing' }
JinjaJsonWriter >> isAscii: aBoolean [

	isAscii := aBoolean
]

{ #category : 'accessing' }
JinjaJsonWriter >> itemSeparator: aString keySeparator: anotherString [

	itemSeparator := aString.
	keySeparator := anotherString
]

{ #category : 'private' }
JinjaJsonWriter >> keyFrom: aValue [

	aValue ifNil: [ ^ 'null' ].
	aValue == true ifTrue: [ ^ 'true' ].
	aValue == false ifTrue: [ ^ 'false' ].
	aValue jinjaType isText ifTrue: [ ^ run textOf: aValue ].
	aValue jinjaType isNumeric ifTrue: [ ^ self textOfNumber: aValue ].
	^ JinjaTypeError signal: 'keys must be str, int, float, bool or None, not ' , (aValue jinjaType nameOf: aValue)
]

{ #category : 'private' }
JinjaJsonWriter >> readIndent [

	indent := run textOf: (indent jinjaType isText
			           ifTrue: [ indent ]
			           ifFalse: [ run compute: #* of: ' ' with: indent ])
]

{ #category : 'initialization' }
JinjaJsonWriter >> setRun: aRun [

	run := aRun.
	isAscii := true.
	sortsKeys := false.
	itemSeparator := ', '.
	keySeparator := ': '.
	open := OrderedCollection new
]

{ #category : 'accessing' }
JinjaJsonWriter >> sortsKeys: aBoolean [

	sortsKeys := aBoolean
]

{ #category : 'writing' }
JinjaJsonWriter >> textOf: aValue [
	"Python writes a string without a look at the indentation."

	(indent isNil or: [ aValue jinjaType isText ]) ifFalse: [ self readIndent ].
	^ String streamContents: [ :aStream |
			  stream := aStream.
			  self write: aValue ]
]

{ #category : 'private' }
JinjaJsonWriter >> textOfNumber: aValue [

	aValue isFloat ifTrue: [
			aValue isNaN ifTrue: [ ^ 'NaN' ].
			aValue isInfinite ifTrue: [
					^ aValue > 0
						  ifTrue: [ 'Infinity' ]
						  ifFalse: [ '-Infinity' ] ] ].
	^ run textOf: aValue
]

{ #category : 'writing' }
JinjaJsonWriter >> write: aValue [

	| type |
	type := aValue jinjaType.
	run tick; checkPositionOf: stream.
	aValue ifNil: [ ^ stream nextPutAll: 'null' ].
	aValue == true ifTrue: [ ^ stream nextPutAll: 'true' ].
	aValue == false ifTrue: [ ^ stream nextPutAll: 'false' ].
	type isText ifTrue: [ ^ self writeString: (run textOf: aValue) ].
	type isNumeric ifTrue: [ ^ self writeNumber: aValue ].
	type isMapping ifTrue: [ ^ self write: aValue with: [ self writeDictionary: aValue ] ].
	type isJsonArray ifTrue: [ ^ self write: aValue with: [ self writeArray: aValue ] ].
	JinjaTypeError signal: ('Object of type {1} is not JSON serializable' format: { (type nameOf: aValue) })
]

{ #category : 'private' }
JinjaJsonWriter >> write: aValue with: aBlock [
	"Write a value that holds others."

	(open anySatisfy: [ :each | each == aValue ]) ifTrue: [ JinjaValueError signal: 'Circular reference detected' ].
	open addLast: aValue.
	run nest: aBlock.
	open removeLast
]

{ #category : 'private' }
JinjaJsonWriter >> writeAll: elements with: aBlock [

	elements ifEmpty: [ ^ self ].
	elements withIndexDo: [ :each :index |
			index > 1 ifTrue: [ stream nextPutAll: itemSeparator ].
			self writeLineAt: open size.
			aBlock value: each ].
	self writeLineAt: open size - 1
]

{ #category : 'private' }
JinjaJsonWriter >> writeArray: aValue [

	run checkSize: aValue size.
	stream nextPut: $[.
	self writeAll: aValue asArray with: [ :each | self write: each asJinjaValue ].
	stream nextPut: $]
]

{ #category : 'private' }
JinjaJsonWriter >> writeCode: anInteger [

	JinjaText
		hexadecimal: anInteger
		size: 4
		prefix: '\u'
		on: stream
]

{ #category : 'private' }
JinjaJsonWriter >> writeDictionary: aValue [

	| pairs |
	pairs := aValue associations asArray.
	sortsKeys ifTrue: [ pairs := run sort: pairs by: [ :each | each key asJinjaValue ] reversed: false ].
	stream nextPut: ${.
	self writeAll: pairs with: [ :each |
			self writeString: (self keyFrom: each key asJinjaValue).
			stream nextPutAll: keySeparator.
			self write: each value asJinjaValue ].
	stream nextPut: $}
]

{ #category : 'private' }
JinjaJsonWriter >> writeEscaped: aCharacter [

	| code index |
	code := aCharacter asInteger.
	index := #( 34 92 10 13 9 12 8 ) indexOf: code.
	index > 0 ifTrue: [
			^ stream
				  nextPut: $\;
				  nextPut: ('"\nrtfb' at: index) ].
	code <= 16rFFFF ifTrue: [ ^ self writeCode: code ].
	self writeCode: 16rD800 + (code - 16r10000 bitShift: -10).
	self writeCode: 16rDC00 + (code - 16r10000 bitAnd: 16r3FF)
]

{ #category : 'private' }
JinjaJsonWriter >> writeLineAt: aLevel [

	indent ifNil: [ ^ self ].
	run checkSize: aLevel * indent size.
	stream nextPut: Character lf.
	aLevel timesRepeat: [ stream nextPutAll: indent ]
]

{ #category : 'private' }
JinjaJsonWriter >> writeNumber: aValue [

	stream nextPutAll: (self textOfNumber: aValue)
]

{ #category : 'private' }
JinjaJsonWriter >> writeString: aString [

	stream nextPut: $".
	JinjaText
		write: aString
		on: stream
		replacing: (self class escapes: isAscii)
		with: [ :each :output | self writeEscaped: each ].
	stream nextPut: $"
]
