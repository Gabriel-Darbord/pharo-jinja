"
I am `a + b`, or another operator between two values.
"
Class {
	#name : 'JinjaOperationNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'operator',
		'left',
		'right',
		'operation'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaOperationNode >> bindIn: aScope [

	operation := JinjaOperator for: operator.
	left := left bindIn: aScope.
	right := right bindIn: aScope.
	^ self foldedIn: aScope
]

{ #category : 'enumerating' }
JinjaOperationNode >> childrenDo: aBlock [

	aBlock value: left.
	aBlock value: right
]

{ #category : 'accessing' }
JinjaOperationNode >> left [

	^ left
]

{ #category : 'accessing' }
JinjaOperationNode >> left: anObject [

	left := anObject
]

{ #category : 'accessing' }
JinjaOperationNode >> operator [

	^ operator
]

{ #category : 'accessing' }
JinjaOperationNode >> operator: anObject [

	operator := anObject
]

{ #category : 'accessing' }
JinjaOperationNode >> right [

	^ right
]

{ #category : 'accessing' }
JinjaOperationNode >> right: anObject [

	right := anObject
]

{ #category : 'running' }
JinjaOperationNode >> valueIn: aFrame [

	| value |
	value := left valueIn: aFrame.
	^ operation apply: value with: (right valueIn: aFrame) in: aFrame run
]
