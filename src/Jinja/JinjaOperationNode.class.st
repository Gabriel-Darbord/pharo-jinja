"
I am `a + b`, or another operator between two values.
"
Class {
	#name : 'JinjaOperationNode',
	#superclass : 'JinjaComputedNode',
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
JinjaOperationNode >> bindComputedIn: aScope [

	operation := JinjaOperator for: operator.
	left := left bindIn: aScope.
	right := right bindIn: aScope.
	(operator == #'**' and: [ aScope isVolatile not and: [ self isLeftNegative and: [ right isConstant not ] ] ]) ifTrue: [ ^ self negatedPower ].
	^ self foldedIn: aScope
]

{ #category : 'enumerating' }
JinjaOperationNode >> childrenDo: aBlock [

	aBlock value: left.
	aBlock value: right
]

{ #category : 'private' }
JinjaOperationNode >> isLeftNegative [

	| value |
	left isConstant ifFalse: [ ^ false ].
	value := left value.
	^ value isFloat
		  ifTrue: [ value signBit = 1 ]
		  ifFalse: [ value isInteger and: [ value < 0 ] ]
]

{ #category : 'accessing' }
JinjaOperationNode >> left [

	^ left
]

{ #category : 'accessing' }
JinjaOperationNode >> left: anObject [

	left := anObject
]

{ #category : 'private' }
JinjaOperationNode >> negatedPower [
	"Jinja writes the program `-2 ** x` in Python for `(-2) ** x`, and there the power goes first. With two constants it computes the power itself, and does it right."

	left value: left value negated.
	^ (JinjaSignNode at: self)
		  operator: #-;
		  node: self;
		  yourself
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
