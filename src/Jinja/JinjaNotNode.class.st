"
I am `not a`.
"
Class {
	#name : 'JinjaNotNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'node'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaNotNode >> bindIn: aScope [

	node := node bindIn: aScope.
	^ self foldedIn: aScope
]

{ #category : 'enumerating' }
JinjaNotNode >> childrenDo: aBlock [

	aBlock value: node
]

{ #category : 'accessing' }
JinjaNotNode >> node [

	^ node
]

{ #category : 'accessing' }
JinjaNotNode >> node: anObject [

	node := anObject
]

{ #category : 'running' }
JinjaNotNode >> valueIn: aFrame [

	^ (aFrame run isTrue: (node valueIn: aFrame)) not
]
