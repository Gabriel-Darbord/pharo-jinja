"
I write a value as `pprint.pformat` of Python does: on one line when it fits into 80 characters, and with one element on each line otherwise. Dictionaries are sorted by their keys.
"
Class {
	#name : 'JinjaPrettyPrinter',
	#superclass : 'Object',
	#instVars : [
		'run',
		'stream',
		'open'
	],
	#category : 'Jinja-Filters',
	#package : 'Jinja',
	#tag : 'Filters'
}

{ #category : 'instance creation' }
JinjaPrettyPrinter class >> in: aRun [

	^ self new setRun: aRun
]

{ #category : 'instance creation' }
JinjaPrettyPrinter class >> maximumWidth [

	^ 80
]

{ #category : 'private' }
JinjaPrettyPrinter >> elementsOf: aValue [

	run checkSize: aValue size.
	^ aValue asArray collect: [ :each | each asJinjaValue ]
]

{ #category : 'private' }
JinjaPrettyPrinter >> is: aValue before: anotherValue [
	"Values that can not be compared are sorted by the names of their types."

	^ [ run is: aValue lessThan: anotherValue ]
		  on: JinjaTypeError
		  do: [ (aValue jinjaType nameOf: aValue) < (anotherValue jinjaType nameOf: anotherValue) ]
]

{ #category : 'testing' }
JinjaPrettyPrinter >> isPlain: aValue [
	"A group of `groupby` has its own way to print itself in Python, which `pprint` leaves alone."

	| type |
	type := aValue jinjaType.
	^ type == JinjaGroupType instance or: [ (type isMapping or: [ type isJsonArray ]) not ]
]

{ #category : 'printing' }
JinjaPrettyPrinter >> lineFor: aValue [
	"Answer the value on one line, with the keys of dictionaries sorted."

	| type text |
	(self isPlain: aValue) ifTrue: [ ^ run printOf: aValue ].
	type := aValue jinjaType.
	(open anySatisfy: [ :each | each == aValue ]) ifTrue: [ ^ '<Recursion on {1}>' format: { type name } ].
	self nested: aValue do: [
			text := type isMapping
				        ifTrue: [ self lineForDictionary: aValue ]
				        ifFalse: [ self lineForElements: aValue ] ].
	run checkSize: text size.
	^ text
]

{ #category : 'private' }
JinjaPrettyPrinter >> lineForDictionary: aValue [

	| parts |
	parts := (self sortedPairsOf: aValue) collect: [ :each |
			         String streamContents: [ :line |
				         line << (self lineFor: each key asJinjaValue) << ': ' << (self lineFor: each value asJinjaValue) ] ].
	^ String streamContents: [ :line | line << '{' << (', ' join: parts) << '}' ]
]

{ #category : 'private' }
JinjaPrettyPrinter >> lineForElements: aValue [

	| parts |
	parts := (self elementsOf: aValue) collect: [ :each | self lineFor: each ].
	^ aValue jinjaType brackets first asString , (', ' join: parts) , (aValue jinjaType closingFor: aValue)
]

{ #category : 'private' }
JinjaPrettyPrinter >> nested: aValue do: aBlock [

	open addLast: aValue.
	run nest: aBlock.
	open removeLast
]

{ #category : 'private' }
JinjaPrettyPrinter >> partsOf: aString width: aWidth allowance: allowance [
	"Answer the literals that make the string together, each on a line of its own."

	| parts lines |
	parts := OrderedCollection new.
	lines := JinjaText linesOf: aString withEnds: true.
	lines withIndexDo: [ :line :index |
			| rest text |
			rest := index = lines size
				        ifTrue: [ allowance ]
				        ifFalse: [ 0 ].
			text := JinjaText quote: line.
			text size <= (aWidth - rest)
				ifTrue: [ parts addLast: text ]
				ifFalse: [
						self
							split: line
							width: aWidth
							allowance: rest
							into: parts ] ].
	^ parts
]

{ #category : 'initialization' }
JinjaPrettyPrinter >> setRun: aRun [

	run := aRun.
	open := OrderedCollection new
]

{ #category : 'private' }
JinjaPrettyPrinter >> sortedElementsOf: aValue [
	"Only the elements of a set are sorted."

	| elements |
	elements := self elementsOf: aValue.
	^ aValue jinjaType brackets first = ${
		  ifTrue: [ elements sorted: [ :a :b | (self is: b before: a) not ] ]
		  ifFalse: [ elements ]
]

{ #category : 'private' }
JinjaPrettyPrinter >> sortedPairsOf: aDictionary [

	^ aDictionary associations asArray sorted: [ :a :b | (self is: b key asJinjaValue before: a key asJinjaValue) not ]
]

{ #category : 'private' }
JinjaPrettyPrinter >> split: aString width: aWidth allowance: allowance into: parts [

	| words current |
	words := self wordsOf: aString.
	current := ''.
	words withIndexDo: [ :each :index |
			| candidate width |
			candidate := current , each.
			width := index = words size
				         ifTrue: [ aWidth - allowance ]
				         ifFalse: [ aWidth ].
			(JinjaText quote: candidate) size > width
				ifTrue: [
						current ifNotEmpty: [ parts addLast: (JinjaText quote: current) ].
						current := each ]
				ifFalse: [ current := candidate ] ].
	current ifNotEmpty: [ parts addLast: (JinjaText quote: current) ]
]

{ #category : 'writing' }
JinjaPrettyPrinter >> textOf: aValue [

	^ String streamContents: [ :aStream |
			  stream := aStream.
			  self write: aValue indent: 0 allowance: 0 ]
]

{ #category : 'private' }
JinjaPrettyPrinter >> wordsOf: aString [
	"Answer the words with the space after each."

	| words start |
	words := OrderedCollection new.
	start := 1.
	2 to: aString size do: [ :index |
			((JinjaText isSpace: (aString at: index - 1)) and: [ (JinjaText isSpace: (aString at: index)) not ]) ifTrue: [
					words addLast: (aString copyFrom: start to: index - 1).
					start := index ] ].
	words addLast: (aString allButFirst: start - 1).
	^ words
]

{ #category : 'writing' }
JinjaPrettyPrinter >> write: aValue indent: indent allowance: allowance [
	"The allowance is the space to keep for what follows on the last line."

	| text type |
	text := self lineFor: aValue.
	run checkSize: text size.
	type := aValue jinjaType.
	text size <= (self class maximumWidth - indent - allowance) ifTrue: [ ^ stream nextPutAll: text ].
	(type isText and: [ type isMarkup not ]) ifTrue: [ ^ self writeString: (run textOf: aValue) indent: indent allowance: allowance ].
	type isMapping ifTrue: [ ^ self writeDictionary: aValue indent: indent allowance: allowance ].
	(type brackets isNil or: [ type == JinjaGroupType instance ]) ifTrue: [ ^ stream nextPutAll: text ].
	self writeElementsOf: aValue indent: indent allowance: allowance
]

{ #category : 'private' }
JinjaPrettyPrinter >> writeDictionary: aValue indent: indent allowance: allowance [

	| pairs |
	pairs := self sortedPairsOf: aValue.
	stream nextPut: ${.
	self nested: aValue do: [
			pairs withIndexDo: [ :each :index |
					| isLast key |
					isLast := index = pairs size.
					key := self lineFor: each key asJinjaValue.
					stream
						nextPutAll: key;
						nextPutAll: ': '.
					self write: each value asJinjaValue indent: indent + 1 + key size + 2 allowance: (isLast
							 ifTrue: [ allowance + 1 ]
							 ifFalse: [ 1 ]).
					isLast ifFalse: [ self writeSeparator: indent + 1 ] ] ].
	stream nextPut: $}
]

{ #category : 'private' }
JinjaPrettyPrinter >> writeElementsOf: aValue indent: indent allowance: allowance [

	| end elements |
	elements := self sortedElementsOf: aValue.
	end := aValue jinjaType closingFor: aValue.
	stream nextPut: aValue jinjaType brackets first.
	self nested: aValue do: [
			elements withIndexDo: [ :each :index |
					| isLast |
					isLast := index = elements size.
					self write: each indent: indent + 1 allowance: (isLast
							 ifTrue: [ allowance + end size ]
							 ifFalse: [ 1 ]).
					isLast ifFalse: [ self writeSeparator: indent + 1 ] ] ].
	stream nextPutAll: end
]

{ #category : 'private' }
JinjaPrettyPrinter >> writeLine: indent [

	stream nextPut: Character lf.
	indent timesRepeat: [ stream space ]
]

{ #category : 'private' }
JinjaPrettyPrinter >> writeSeparator: indent [

	stream nextPut: $,.
	self writeLine: indent
]

{ #category : 'private' }
JinjaPrettyPrinter >> writeString: aString indent: indent allowance: allowance [

	| isOuter start parts |
	isOuter := open isEmpty.
	start := isOuter
		         ifTrue: [ indent + 1 ]
		         ifFalse: [ indent ].
	parts := self partsOf: aString width: self class maximumWidth - start allowance: (isOuter
			          ifTrue: [ allowance + 1 ]
			          ifFalse: [ allowance ]).
	parts size = 1 ifTrue: [ ^ stream nextPutAll: parts first ].
	isOuter ifTrue: [ stream nextPut: $( ].
	parts withIndexDo: [ :each :index |
			index > 1 ifTrue: [ self writeLine: start ].
			stream nextPutAll: each ].
	isOuter ifTrue: [ stream nextPut: $) ]
]
