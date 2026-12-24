"
I am `node(arguments)`.
"
Class {
	#name : 'JinjaCallNode',
	#superclass : 'JinjaInvocationNode',
	#instVars : [
		'seesLoop',
		'seesBlock'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'running' }
JinjaCallNode >> apply: aValue with: values keywords: named in: aFrame [
	"Call the value of my node."

	^ self
		  call: aValue
		  with: values
		  keywords: named
		  in: aFrame
]

{ #category : 'binding' }
JinjaCallNode >> bindComputedIn: aScope [

	seesLoop := aScope isLoop.
	seesBlock := aScope isBlock.
	self bindPartsIn: aScope.
	^ node attributeNode ifNil: [ self ] ifNotNil: [ :attribute | (JinjaMethodCallNode at: self) setFrom: self attribute: attribute ]
]

{ #category : 'private' }
JinjaCallNode >> call: aFunction with: values keywords: named in: aFrame [
	"A function that asks for the context also sees what the loop or the block that I am written in has set."

	| before value |
	(seesLoop or: [ seesBlock ]) ifFalse: [
			^ aFunction jinjaType
				  call: aFunction
				  with: values
				  keywords: named
				  in: aFrame ].
	before := aFrame call.
	aFrame call: self.
	value := aFunction jinjaType
		         call: aFunction
		         with: values
		         keywords: named
		         in: aFrame.
	aFrame call: before.
	^ value
]

{ #category : 'private' }
JinjaCallNode >> functionIn: aFrame [
	"Answer the value of my node, which I look at before my arguments."

	^ node valueIn: aFrame
]

{ #category : 'testing' }
JinjaCallNode >> isCall [

	^ true
]

{ #category : 'accessing' }
JinjaCallNode >> kindName [

	^ 'call'
]

{ #category : 'testing' }
JinjaCallNode >> seesBlock [
	"Answer whether I am written in a block, and not in something inside of it that has its own variables."

	^ seesBlock
]

{ #category : 'testing' }
JinjaCallNode >> seesLoop [
	"Answer whether I am written in a loop, and not in something inside of it that has its own variables."

	^ seesLoop
]

{ #category : 'running' }
JinjaCallNode >> valueIn: aFrame [

	| value values |
	value := self functionIn: aFrame.
	values := self argumentsIn: aFrame.
	^ self
		  apply: value
		  with: values
		  keywords: (self keywordsIn: aFrame)
		  in: aFrame
]

{ #category : 'running' }
JinjaCallNode >> valueIn: aFrame caller: aMacro [
	"Call something for a `call` block, whose body is the macro."

	| value values named |
	value := self functionIn: aFrame.
	values := self argumentsIn: aFrame.
	named := self keywordsIn: aFrame.
	(named anySatisfy: [ :each | each key = 'caller' ]) ifTrue: [
		JinjaTypeError signal: 'got multiple values for keyword argument ''caller''' ].
	^ self
		  apply: value
		  with: values
		  keywords: (named copyWith: 'caller' -> aMacro)
		  in: aFrame
]
