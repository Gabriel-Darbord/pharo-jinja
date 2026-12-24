"
I make the text of my node safe when the template escapes, so that it is not escaped again. The translations use me.
"
Class {
	#name : 'JinjaMarkSafeNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'node'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaMarkSafeNode >> bindIn: aScope [

	node := node bindIn: aScope
]

{ #category : 'enumerating' }
JinjaMarkSafeNode >> childrenDo: aBlock [

	aBlock value: node
]

{ #category : 'accessing' }
JinjaMarkSafeNode >> node [

	^ node
]

{ #category : 'accessing' }
JinjaMarkSafeNode >> node: anObject [

	node := anObject
]

{ #category : 'running' }
JinjaMarkSafeNode >> valueIn: aFrame [

	^ aFrame run markupOf: (node valueIn: aFrame)
]
