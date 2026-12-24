"
I pass the value of `node` to the `finalize` function of the environment before it is written.
"
Class {
	#name : 'JinjaFinalizeNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'node'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'enumerating' }
JinjaFinalizeNode >> childrenDo: aBlock [

	aBlock value: node
]

{ #category : 'accessing' }
JinjaFinalizeNode >> node [

	^ node
]

{ #category : 'accessing' }
JinjaFinalizeNode >> node: anObject [

	node := anObject
]

{ #category : 'running' }
JinjaFinalizeNode >> valueIn: aFrame [

	^ aFrame run environment finalizeBlock call: { (node valueIn: aFrame) } keywords: #(  ) in: aFrame
]
