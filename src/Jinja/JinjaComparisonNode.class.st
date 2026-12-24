"
I am `a < b <= c`: I have one operator for each operand after the first node.
"
Class {
	#name : 'JinjaComparisonNode',
	#superclass : 'JinjaComputedNode',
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
JinjaComparisonNode >> bindComputedIn: aScope [
	"In `1 < 0 < x` the first comparison is false already, so that x does not count."

	| isKnown |
	node := node bindIn: aScope.
	isKnown := node isConstant.
	1 to: operands size do: [ :index |
			operands at: index put: ((operands at: index) bindIn: aScope).
			isKnown := isKnown and: [ (operands at: index) isConstant ].
			(isKnown and: [ index < operands size and: [ self isFalseAt: index in: aScope ] ]) ifTrue: [
					index + 1 to: operands size do: [ :next | (operands at: next) bindIn: aScope soft ].
					^ (JinjaConstantNode at: self) value: false ] ].
	^ self foldedIn: aScope
]

{ #category : 'enumerating' }
JinjaComparisonNode >> childrenDo: aBlock [

	aBlock value: node.
	operands do: aBlock
]

{ #category : 'private' }
JinjaComparisonNode >> isFalseAt: index in: aScope [
	"Answer whether the comparison with one of the operands is false, when both sides are constant."

	| folded |
	folded := aScope fold: ((self class at: self)
			           node: (index = 1
					            ifTrue: [ node ]
					            ifFalse: [ operands at: index - 1 ]);
			           operators: { (operators at: index) };
			           operands: { (operands at: index) };
			           yourself).
	^ folded isConstant and: [ folded value not ]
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
