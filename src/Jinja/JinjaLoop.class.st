"
I am the variable `loop` of a `for` block. I count the elements, and look one element ahead when a template asks for `loop.last` or `loop.nextitem`.

`loop(children)` runs the same block for other values, when it is `recursive`.

```smalltalk
(JinjaTemplate fromString: '{% for tea in [""green"", ""black""] %}{{ loop.index }}. {{ tea }}{{ "", "" if not loop.last }}{% endfor %}') render.
	""'1. green, 2. black'""
```
"
Class {
	#name : 'JinjaLoop',
	#superclass : 'JinjaObject',
	#instVars : [
		'iterator',
		'source',
		'node',
		'frame',
		'depth',
		'index',
		'previous',
		'current',
		'following',
		'size',
		'changes'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JinjaLoop class >> over: anIterator of: aValue node: aForNode frame: aFrame depth: anInteger [
	"The value is what the loop goes over, or JinjaMissing when a condition leaves out some of its elements."

	^ self new
		  setIterator: anIterator
		  source: aValue
		  node: aForNode
		  frame: aFrame
		  depth: anInteger
]

{ #category : 'template' }
JinjaLoop >> call: arguments keywords: keywords in: aFrame [

	node isRecursive ifFalse: [ JinjaTypeError signal: 'The loop must have the ''recursive'' marker to be called recursively.' ].
	^ node valueOf: (self signature bind: arguments keywords: keywords for: 'loop') first depth: depth + 1 from: frame
]

{ #category : 'testing' }
JinjaLoop >> changed: values [
	"Answer whether the values are others than when I was asked before."

	<jinjaMethod: 'changed' arguments: #( '*value' )>
	(changes ~~ JinjaMissing and: [ frame run does: changes equal: values ]) ifTrue: [ ^ false ].
	changes := values.
	^ true
]

{ #category : 'private' }
JinjaLoop >> computeSize [

	| rest |
	(source == JinjaMissing or: [ (source jinjaType isSized: source) not ]) ifFalse: [
		^ source jinjaType sizeOf: source in: frame run ].
	rest := frame run arrayFrom: iterator.
	iterator := JinjaSequenceIterator on: rest.
	^ rest size + index + (following == JinjaMissing
		   ifTrue: [ 0 ]
		   ifFalse: [ 1 ])
]

{ #category : 'accessing' }
JinjaLoop >> cycle: items [

	<jinjaMethod: 'cycle' arguments: #( '*args' )>
	items ifEmpty: [ JinjaTypeError signal: 'no items for cycling given' ].
	^ items at: index - 1 \\ items size + 1
]

{ #category : 'accessing' }
JinjaLoop >> depth [

	<jinjaAttribute: 'depth'>
	^ depth + 1
]

{ #category : 'accessing' }
JinjaLoop >> depthFromZero [

	<jinjaAttribute: 'depth0'>
	^ depth
]

{ #category : 'accessing' }
JinjaLoop >> index [

	<jinjaAttribute: 'index'>
	^ index
]

{ #category : 'accessing' }
JinjaLoop >> indexFromEnd [

	<jinjaAttribute: 'revindex'>
	^ self size - index + 1
]

{ #category : 'accessing' }
JinjaLoop >> indexFromEndFromZero [

	<jinjaAttribute: 'revindex0'>
	^ self size - index
]

{ #category : 'accessing' }
JinjaLoop >> indexFromZero [

	<jinjaAttribute: 'index0'>
	^ index - 1
]

{ #category : 'testing' }
JinjaLoop >> isCallable [

	^ true
]

{ #category : 'testing' }
JinjaLoop >> isFirst [

	<jinjaAttribute: 'first'>
	^ index = 1
]

{ #category : 'testing' }
JinjaLoop >> isLast [

	<jinjaAttribute: 'last'>
	^ self peek == JinjaMissing
]

{ #category : 'testing' }
JinjaLoop >> isSized [

	^ true
]

{ #category : 'enumerating' }
JinjaLoop >> next [
	"Go to the next item and answer it, or JinjaMissing at the end."

	| item |
	item := self peek.
	item == JinjaMissing ifTrue: [ ^ item ].
	following := JinjaMissing.
	index := index + 1.
	previous := current.
	^ current := item
]

{ #category : 'accessing' }
JinjaLoop >> nextItem [

	<jinjaAttribute: 'nextitem'>
	^ self isLast
		  ifTrue: [ self undefined: 'there is no next item' ]
		  ifFalse: [ following ]
]

{ #category : 'private' }
JinjaLoop >> peek [

	following == JinjaMissing ifTrue: [ following := iterator next ].
	^ following
]

{ #category : 'accessing' }
JinjaLoop >> previousItem [

	<jinjaAttribute: 'previtem'>
	^ index = 1
		  ifTrue: [ self undefined: 'there is no previous item' ]
		  ifFalse: [ previous ]
]

{ #category : 'template' }
JinjaLoop >> printTemplateOn: aStream in: aRun [

	aStream
		nextPutAll: '<LoopContext ';
		print: index;
		nextPut: $/;
		print: self size;
		nextPut: $>
]

{ #category : 'accessing' }
JinjaLoop >> pythonModule [

	^ 'jinja2.runtime.'
]

{ #category : 'accessing' }
JinjaLoop >> pythonName [

	^ 'LoopContext'
]

{ #category : 'initialization' }
JinjaLoop >> setIterator: anIterator source: aValue node: aForNode frame: aFrame depth: anInteger [

	iterator := anIterator.
	source := aValue.
	node := aForNode.
	frame := aFrame.
	depth := anInteger.
	index := 0.
	previous := current := following := changes := JinjaMissing
]

{ #category : 'private' }
JinjaLoop >> signature [

	^ JinjaSignature from: #( iterable )
]

{ #category : 'accessing' }
JinjaLoop >> size [
	"Elements that nobody has counted are all taken out of the iterator for this."

	<jinjaAttribute: 'length'>
	^ size ifNil: [ size := self computeSize ]
]

{ #category : 'template' }
JinjaLoop >> sizeIn: aRun [

	^ self size
]

{ #category : 'private' }
JinjaLoop >> undefined: aString [

	^ frame run environment undefinedClass hint: aString
]
