"
I write the value of `node` as text. The binder makes me from the parts of a `JinjaOutputNode` that are not constant.
"
Class {
	#name : 'JinjaPrintNode',
	#superclass : 'JinjaStatementNode',
	#instVars : [
		'node'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'enumerating' }
JinjaPrintNode >> childrenDo: aBlock [

	aBlock value: node
]

{ #category : 'accessing' }
JinjaPrintNode >> node [

	^ node
]

{ #category : 'accessing' }
JinjaPrintNode >> node: anObject [

	node := anObject
]

{ #category : 'running' }
JinjaPrintNode >> runIn: aFrame [

	| run |
	run := aFrame run.
	run lineNumber: lineNumber.
	run write: (run textOf: (node valueIn: aFrame)).
	^ nil
]
