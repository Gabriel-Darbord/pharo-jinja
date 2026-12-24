"
I am `{% do items.append(1) %}`: an expression whose value is not printed.
"
Class {
	#name : 'JinjaExpressionStatementNode',
	#superclass : 'JinjaStatementNode',
	#instVars : [
		'node'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaExpressionStatementNode >> bindIn: aScope [

	node := node bindIn: aScope.
	^ { self }
]

{ #category : 'enumerating' }
JinjaExpressionStatementNode >> childrenDo: aBlock [

	aBlock value: node
]

{ #category : 'accessing' }
JinjaExpressionStatementNode >> node [

	^ node
]

{ #category : 'accessing' }
JinjaExpressionStatementNode >> node: anObject [

	node := anObject
]

{ #category : 'running' }
JinjaExpressionStatementNode >> runIn: aFrame [

	aFrame run lineNumber: lineNumber.
	node valueIn: aFrame.
	^ nil
]
