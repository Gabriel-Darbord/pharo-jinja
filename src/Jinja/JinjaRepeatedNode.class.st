"
I am an expression that is constant, but whose value is a list or a dictionary, which a template could change. So the value is made again each time, and everything around me can still be computed before the rendering.
"
Class {
	#name : 'JinjaRepeatedNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'node'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaRepeatedNode >> attributeNode [

	^ node attributeNode
]

{ #category : 'binding' }
JinjaRepeatedNode >> bindIn: aScope [
	"My node is bound already."

	
]

{ #category : 'enumerating' }
JinjaRepeatedNode >> childrenDo: aBlock [

	aBlock value: node
]

{ #category : 'testing' }
JinjaRepeatedNode >> isConstant [

	^ true
]

{ #category : 'accessing' }
JinjaRepeatedNode >> node [

	^ node
]

{ #category : 'accessing' }
JinjaRepeatedNode >> node: aNode [

	node := aNode
]

{ #category : 'running' }
JinjaRepeatedNode >> valueIn: aFrame [

	^ node valueIn: aFrame
]
