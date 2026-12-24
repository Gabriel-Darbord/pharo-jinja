"
I run `node` only when the template has not extended another one so far. The text of a template that extends another one is not written, but a condition may decide whether it does.
"
Class {
	#name : 'JinjaUnlessExtendedNode',
	#superclass : 'JinjaStatementNode',
	#instVars : [
		'node'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'enumerating' }
JinjaUnlessExtendedNode >> childrenDo: aBlock [

	aBlock value: node
]

{ #category : 'accessing' }
JinjaUnlessExtendedNode >> node [

	^ node
]

{ #category : 'accessing' }
JinjaUnlessExtendedNode >> node: anObject [

	node := anObject
]

{ #category : 'running' }
JinjaUnlessExtendedNode >> runIn: aFrame [

	^ aFrame root parentTemplate ifNil: [ node runIn: aFrame ] ifNotNil: [ nil ]
]
