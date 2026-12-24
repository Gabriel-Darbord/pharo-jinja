"
I am `node[start:stop:step]`.
"
Class {
	#name : 'JinjaSliceNode',
	#superclass : 'JinjaComputedNode',
	#instVars : [
		'node',
		'start',
		'stop',
		'step',
		'isRepeated'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaSliceNode >> beRepeated [

	isRepeated := true.
	super beRepeated
]

{ #category : 'binding' }
JinjaSliceNode >> bindComputedIn: aScope [

	node := node bindIn: aScope.
	start ifNotNil: [ start := start bindIn: aScope ].
	stop ifNotNil: [ stop := stop bindIn: aScope ].
	step ifNotNil: [ step := step bindIn: aScope ].
	^ self foldedIn: aScope
]

{ #category : 'enumerating' }
JinjaSliceNode >> childrenDo: aBlock [

	{
		node.
		start.
		stop.
		step } do: [ :each | each ifNotNil: [ aBlock value: each ] ]
]

{ #category : 'initialization' }
JinjaSliceNode >> initialize [

	super initialize.
	isRepeated := false
]

{ #category : 'testing' }
JinjaSliceNode >> isConstant [

	^ self hasConstantParts
]

{ #category : 'testing' }
JinjaSliceNode >> isSlice [

	^ true
]

{ #category : 'accessing' }
JinjaSliceNode >> kindName [

	^ 'getitem'
]

{ #category : 'accessing' }
JinjaSliceNode >> node [

	^ node
]

{ #category : 'accessing' }
JinjaSliceNode >> node: anObject [

	node := anObject
]

{ #category : 'accessing' }
JinjaSliceNode >> start [

	^ start
]

{ #category : 'accessing' }
JinjaSliceNode >> start: anObject [

	start := anObject
]

{ #category : 'accessing' }
JinjaSliceNode >> step [

	^ step
]

{ #category : 'accessing' }
JinjaSliceNode >> step: anObject [

	step := anObject
]

{ #category : 'accessing' }
JinjaSliceNode >> stop [

	^ stop
]

{ #category : 'accessing' }
JinjaSliceNode >> stop: anObject [

	stop := anObject
]

{ #category : 'binding' }
JinjaSliceNode >> subscriptOf: aNode at: aToken [
	"I am complete already when I stand between parentheses, as in `a[(b[1:])]`."

	node ifNotNil: [ ^ super subscriptOf: aNode at: aToken ].
	node := aNode
]

{ #category : 'running' }
JinjaSliceNode >> valueIn: aFrame [

	| value from to by |
	value := node valueIn: aFrame.
	from := start ifNotNil: [ start valueIn: aFrame ].
	to := stop ifNotNil: [ stop valueIn: aFrame ].
	by := step ifNotNil: [ step valueIn: aFrame ].
	^ isRepeated
		  ifTrue: [
				  aFrame run
					  constantSlice: value
					  from: from
					  to: to
					  by: by ]
		  ifFalse: [
				  aFrame run
					  slice: value
					  from: from
					  to: to
					  by: by ]
]
