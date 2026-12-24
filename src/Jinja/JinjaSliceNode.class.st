"
I am `node[start:stop:step]`.
"
Class {
	#name : 'JinjaSliceNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'node',
		'start',
		'stop',
		'step'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaSliceNode >> bindIn: aScope [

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

	node := aNode
]

{ #category : 'running' }
JinjaSliceNode >> valueIn: aFrame [

	| value from to |
	value := node valueIn: aFrame.
	from := start ifNotNil: [ start valueIn: aFrame ].
	to := stop ifNotNil: [ stop valueIn: aFrame ].
	^ aFrame run
		  slice: value
		  from: from
		  to: to
		  by: (step ifNotNil: [ step valueIn: aFrame ])
]
