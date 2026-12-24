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

{ #category : 'binding' }
JinjaCallNode >> bindIn: aScope [

	seesLoop := aScope isLoop.
	seesBlock := aScope isBlock.
	^ self bindPartsIn: aScope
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

{ #category : 'evaluating' }
JinjaCallNode >> valueIn: aFrame [

	| callee values |
	callee := node valueIn: aFrame.
	values := self argumentsIn: aFrame.
	^ self
		  call: callee
		  with: values
		  keywords: (self keywordsIn: aFrame)
		  in: aFrame
]

{ #category : 'evaluating' }
JinjaCallNode >> valueIn: aFrame caller: aMacro [
	"Call something for a `call` block, whose body is the macro."

	| callee values named |
	callee := node valueIn: aFrame.
	values := self argumentsIn: aFrame.
	named := self keywordsIn: aFrame.
	(named anySatisfy: [ :each | each key = 'caller' ]) ifTrue: [
		JinjaTypeError signal: 'got multiple values for keyword argument ''caller''' ].
	^ self
		  call: callee
		  with: values
		  keywords: (named copyWith: 'caller' -> aMacro)
		  in: aFrame
]
