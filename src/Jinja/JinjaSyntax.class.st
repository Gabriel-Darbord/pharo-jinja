"
I say how the marks of a template look, and what becomes of the space around them. My defaults are those of Jinja.

```smalltalk
| environment |
environment := JinjaEnvironment new.
environment syntax
	variableStart: '${';
	variableEnd: '}'.
(environment templateFromString: 'Hello ${ name }!') render: { 'name' -> 'Ada' } asDictionary
	""'Hello Ada!'""
```

- `trimBlocks: true` removes the first newline after a block, `lstripBlocks: true` the space before a block on its line.
- `lineStatementPrefix: '#'` makes a line that starts with # a statement, `lineCommentPrefix: '##'` makes the rest of a line a comment.
- `keepTrailingNewline: true` keeps the newline at the end of the template.
- `newlineSequence:` is how a new line is written in the result.
"
Class {
	#name : 'JinjaSyntax',
	#superclass : 'Object',
	#instVars : [
		'blockStart',
		'blockEnd',
		'variableStart',
		'variableEnd',
		'commentStart',
		'commentEnd',
		'lineStatementPrefix',
		'lineCommentPrefix',
		'trimBlocks',
		'lstripBlocks',
		'newlineSequence',
		'keepTrailingNewline'
	],
	#category : 'Jinja-Reading',
	#package : 'Jinja',
	#tag : 'Reading'
}

{ #category : 'accessing' }
JinjaSyntax >> blockEnd [

	^ blockEnd
]

{ #category : 'accessing' }
JinjaSyntax >> blockEnd: aString [

	blockEnd := aString
]

{ #category : 'accessing' }
JinjaSyntax >> blockStart [

	^ blockStart
]

{ #category : 'accessing' }
JinjaSyntax >> blockStart: aString [

	blockStart := aString
]

{ #category : 'accessing' }
JinjaSyntax >> commentEnd [

	^ commentEnd
]

{ #category : 'accessing' }
JinjaSyntax >> commentEnd: aString [

	commentEnd := aString
]

{ #category : 'accessing' }
JinjaSyntax >> commentStart [

	^ commentStart
]

{ #category : 'accessing' }
JinjaSyntax >> commentStart: aString [

	commentStart := aString
]

{ #category : 'testing' }
JinjaSyntax >> hasLinePrefix [

	^ lineStatementPrefix isNotNil or: [ lineCommentPrefix isNotNil ]
]

{ #category : 'initialization' }
JinjaSyntax >> initialize [

	super initialize.
	blockStart := '{%'.
	blockEnd := '%}'.
	variableStart := '{{'.
	variableEnd := '}}'.
	commentStart := '{#'.
	commentEnd := '#}'.
	trimBlocks := false.
	lstripBlocks := false.
	keepTrailingNewline := false.
	newlineSequence := String lf
]

{ #category : 'accessing' }
JinjaSyntax >> keepTrailingNewline [

	^ keepTrailingNewline
]

{ #category : 'accessing' }
JinjaSyntax >> keepTrailingNewline: aBoolean [

	keepTrailingNewline := aBoolean
]

{ #category : 'accessing' }
JinjaSyntax >> lineCommentPrefix [

	^ lineCommentPrefix
]

{ #category : 'accessing' }
JinjaSyntax >> lineCommentPrefix: aStringOrNil [

	lineCommentPrefix := aStringOrNil
]

{ #category : 'accessing' }
JinjaSyntax >> lineStatementPrefix [

	^ lineStatementPrefix
]

{ #category : 'accessing' }
JinjaSyntax >> lineStatementPrefix: aStringOrNil [

	lineStatementPrefix := aStringOrNil
]

{ #category : 'accessing' }
JinjaSyntax >> lstripBlocks [

	^ lstripBlocks
]

{ #category : 'accessing' }
JinjaSyntax >> lstripBlocks: aBoolean [

	lstripBlocks := aBoolean
]

{ #category : 'accessing' }
JinjaSyntax >> newlineSequence [

	^ newlineSequence
]

{ #category : 'accessing' }
JinjaSyntax >> newlineSequence: aString [

	newlineSequence := aString
]

{ #category : 'accessing' }
JinjaSyntax >> openers [
	"Answer the kinds of marks with their text, in the order in which they are tried: the longest first."

	| openers |
	openers := OrderedCollection new.
	openers
		add: #variable -> variableStart;
		add: #comment -> commentStart;
		add: #block -> blockStart.
	lineCommentPrefix ifNotNil: [ openers add: #lineComment -> lineCommentPrefix afterIndex: 1 ].
	lineStatementPrefix ifNotNil: [ openers add: #lineStatement -> lineStatementPrefix afterIndex: 1 ].
	^ openers asArray sort: [ :a :b |
			  a value size = b value size
				  ifTrue: [ (openers indexOf: a) <= (openers indexOf: b) ]
				  ifFalse: [ a value size > b value size ] ]
]

{ #category : 'accessing' }
JinjaSyntax >> trimBlocks [

	^ trimBlocks
]

{ #category : 'accessing' }
JinjaSyntax >> trimBlocks: aBoolean [

	trimBlocks := aBoolean
]

{ #category : 'validating' }
JinjaSyntax >> validate [
	"Refuse the marks that a template could not tell apart, as Jinja does."

	({
		 blockStart.
		 variableStart.
		 commentStart } asSet size = 3 and: [
			 {
				 blockStart.
				 variableStart.
				 commentStart.
				 blockEnd.
				 variableEnd.
				 commentEnd } noneSatisfy: [ :each | each isEmpty ] ]) ifFalse: [
		JinjaValueError signal: 'block, variable and comment start strings must be different' ].
	({
		 String lf.
		 String crlf.
		 String cr } includes: newlineSequence) ifFalse: [ JinjaValueError signal: 'the newline sequence must be LF, CR or CR LF' ]
]

{ #category : 'accessing' }
JinjaSyntax >> variableEnd [

	^ variableEnd
]

{ #category : 'accessing' }
JinjaSyntax >> variableEnd: aString [

	variableEnd := aString
]

{ #category : 'accessing' }
JinjaSyntax >> variableStart [

	^ variableStart
]

{ #category : 'accessing' }
JinjaSyntax >> variableStart: aString [

	variableStart := aString
]
