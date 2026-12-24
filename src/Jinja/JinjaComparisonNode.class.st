"
I am `a < b <= c`: I have one operator for each operand after the first node.
"
Class {
	#name : 'JinjaComparisonNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'node',
		'operators',
		'operands'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaComparisonNode >> bindIn: aScope [

	node := node bindIn: aScope.
	operands := operands collect: [ :each | each bindIn: aScope ].
	^ self foldedIn: aScope
]

{ #category : 'enumerating' }
JinjaComparisonNode >> childrenDo: aBlock [

	aBlock value: node.
	operands do: aBlock
]

{ #category : 'accessing' }
JinjaComparisonNode >> kindName [

	^ 'compare'
]

{ #category : 'accessing' }
JinjaComparisonNode >> node [

	^ node
]

{ #category : 'accessing' }
JinjaComparisonNode >> node: anObject [

	node := anObject
]

{ #category : 'accessing' }
JinjaComparisonNode >> operands [

	^ operands
]

{ #category : 'accessing' }
JinjaComparisonNode >> operands: anObject [

	operands := anObject
]

{ #category : 'accessing' }
JinjaComparisonNode >> operators [

	^ operators
]

{ #category : 'accessing' }
JinjaComparisonNode >> operators: anObject [

	operators := anObject
]

{ #category : 'running' }
JinjaComparisonNode >> valueIn: aFrame [
	"`a < b < c` is true when both comparisons are, and b is only computed once."

	| run left |
	run := aFrame run.
	left := node valueIn: aFrame.
	1 to: operands size do: [ :index |
			| right |
			right := (operands at: index) valueIn: aFrame.
			(run is: left related: (operators at: index) to: right) ifFalse: [ ^ false ].
			left := right ].
	^ true
]
