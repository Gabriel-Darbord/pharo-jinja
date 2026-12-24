"
I am `a and b`.
"
Class {
	#name : 'JinjaAndNode',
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
JinjaAndNode >> bindIn: aScope [

	left := left bindIn: aScope.
	left isConstant ifTrue: [
			^ (aScope binder isTrue: left)
				  ifTrue: [ right bindIn: aScope ]
				  ifFalse: [ left ] ].
	right := right bindIn: aScope
]

{ #category : 'enumerating' }
JinjaAndNode >> childrenDo: aBlock [

	aBlock value: left.
	aBlock value: right
]

{ #category : 'accessing' }
JinjaAndNode >> left [

	^ left
]

{ #category : 'accessing' }
JinjaAndNode >> left: anObject [

	left := anObject
]

{ #category : 'accessing' }
JinjaAndNode >> right [

	^ right
]

{ #category : 'accessing' }
JinjaAndNode >> right: anObject [

	right := anObject
]

{ #category : 'running' }
JinjaAndNode >> valueIn: aFrame [

	| value |
	value := left valueIn: aFrame.
	^ (aFrame run isTrue: value)
		  ifTrue: [ right valueIn: aFrame ]
		  ifFalse: [ value ]
]
