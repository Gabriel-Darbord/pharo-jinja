"
I am `node.attribute`.
"
Class {
	#name : 'JinjaAttributeNode',
	#superclass : 'JinjaComputedNode',
	#instVars : [
		'node',
		'attribute'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaAttributeNode >> attribute [

	^ attribute
]

{ #category : 'accessing' }
JinjaAttributeNode >> attribute: anObject [

	attribute := anObject
]

{ #category : 'accessing' }
JinjaAttributeNode >> attributeNode [

	^ self
]

{ #category : 'binding' }
JinjaAttributeNode >> bindComputedIn: aScope [

	node := node bindIn: aScope.
	^ self foldedIn: aScope
]

{ #category : 'enumerating' }
JinjaAttributeNode >> childrenDo: aBlock [

	aBlock value: node
]

{ #category : 'accessing' }
JinjaAttributeNode >> kindName [

	^ 'getattr'
]

{ #category : 'accessing' }
JinjaAttributeNode >> node [

	^ node
]

{ #category : 'accessing' }
JinjaAttributeNode >> node: anObject [

	node := anObject
]

{ #category : 'running' }
JinjaAttributeNode >> valueIn: aFrame [

	^ aFrame run attribute: attribute of: (node valueIn: aFrame)
]
