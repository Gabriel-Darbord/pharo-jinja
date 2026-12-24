"
I am `a and b`.
"
Class {
	#name : 'JinjaAndNode',
	#superclass : 'JinjaComputedNode',
	#instVars : [
		'left',
		'right'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaAndNode >> bindComputedIn: aScope [
	"Jinja also computes the part that is not needed, but does not mind when it has a filter that does not exist."

	left := left bindIn: aScope.
	left isConstant ifTrue: [
			(aScope binder isTrue: left) ifTrue: [ ^ right bindIn: aScope ].
			right bindIn: aScope soft.
			^ left ].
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
