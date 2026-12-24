"
I am `{% set a = 1 %}`.
"
Class {
	#name : 'JinjaAssignNode',
	#superclass : 'JinjaStatementNode',
	#instVars : [
		'target',
		'node',
		'namespaces',
		'publication'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaAssignNode >> bindIn: aScope [

	publication := aScope publicationOf: target targetNames.
	target := target bindTargetIn: aScope.
	node := node bindIn: aScope.
	^ { self }
]

{ #category : 'enumerating' }
JinjaAssignNode >> childrenDo: aBlock [

	aBlock value: target.
	aBlock value: node
]

{ #category : 'binding' }
JinjaAssignNode >> gatherIn: aSymbols [

	node gatherIn: aSymbols.
	target gatherIn: aSymbols
]

{ #category : 'accessing' }
JinjaAssignNode >> node [

	^ node
]

{ #category : 'accessing' }
JinjaAssignNode >> node: anObject [

	node := anObject
]

{ #category : 'running' }
JinjaAssignNode >> runIn: aFrame [

	aFrame run lineNumber: lineNumber.
	target checkIn: aFrame.
	target store: (node valueIn: aFrame) in: aFrame.
	publication publishFrom: aFrame.
	^ nil
]

{ #category : 'accessing' }
JinjaAssignNode >> target [

	^ target
]

{ #category : 'accessing' }
JinjaAssignNode >> target: anObject [

	target := anObject
]
