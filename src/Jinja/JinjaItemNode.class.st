"
I am `node[argument]`.
"
Class {
	#name : 'JinjaItemNode',
	#superclass : 'JinjaComputedNode',
	#instVars : [
		'node',
		'argument'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaItemNode >> argument [

	^ argument
]

{ #category : 'accessing' }
JinjaItemNode >> argument: anObject [

	argument := anObject
]

{ #category : 'binding' }
JinjaItemNode >> bindComputedIn: aScope [

	node := node bindIn: aScope.
	argument := argument bindIn: aScope.
	^ self foldedIn: aScope
]

{ #category : 'enumerating' }
JinjaItemNode >> childrenDo: aBlock [

	aBlock value: node.
	aBlock value: argument
]

{ #category : 'accessing' }
JinjaItemNode >> kindName [

	^ 'getitem'
]

{ #category : 'accessing' }
JinjaItemNode >> node [

	^ node
]

{ #category : 'accessing' }
JinjaItemNode >> node: anObject [

	node := anObject
]

{ #category : 'running' }
JinjaItemNode >> valueIn: aFrame [

	| value |
	value := node valueIn: aFrame.
	^ aFrame run itemOf: value at: (argument valueIn: aFrame)
]
