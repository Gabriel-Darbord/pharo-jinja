"
I am `a or b`.
"
Class {
	#name : 'JinjaOrNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'left',
		'right'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaOrNode >> bindIn: aScope [

	left := left bindIn: aScope.
	left isConstant ifTrue: [
			^ (aScope binder isTrue: left)
				  ifTrue: [ left ]
				  ifFalse: [ right bindIn: aScope ] ].
	right := right bindIn: aScope
]

{ #category : 'enumerating' }
JinjaOrNode >> childrenDo: aBlock [

	aBlock value: left.
	aBlock value: right
]

{ #category : 'accessing' }
JinjaOrNode >> left [

	^ left
]

{ #category : 'accessing' }
JinjaOrNode >> left: anObject [

	left := anObject
]

{ #category : 'accessing' }
JinjaOrNode >> right [

	^ right
]

{ #category : 'accessing' }
JinjaOrNode >> right: anObject [

	right := anObject
]

{ #category : 'running' }
JinjaOrNode >> valueIn: aFrame [

	| value |
	value := left valueIn: aFrame.
	^ (aFrame run isTrue: value)
		  ifTrue: [ value ]
		  ifFalse: [ right valueIn: aFrame ]
]
