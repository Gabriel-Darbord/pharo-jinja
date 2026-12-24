"
I am `ns.count` in `{% set ns.count = 1 %}`.
"
Class {
	#name : 'JinjaNamespaceNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'name',
		'attribute',
		'reference'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaNamespaceNode >> attribute [

	^ attribute
]

{ #category : 'accessing' }
JinjaNamespaceNode >> attribute: anObject [

	attribute := anObject
]

{ #category : 'binding' }
JinjaNamespaceNode >> bindTargetIn: aScope [

	reference := aScope accessTo: name from: self
]

{ #category : 'running' }
JinjaNamespaceNode >> checkIn: aFrame [

	(reference storedValueIn: aFrame) isJinjaNamespace ifFalse: [
		JinjaRuntimeError signal: 'cannot assign attribute on non-namespace object' ]
]

{ #category : 'binding' }
JinjaNamespaceNode >> gatherIn: aSymbols [

	aSymbols load: name
]

{ #category : 'testing' }
JinjaNamespaceNode >> isAssignable [

	^ true
]

{ #category : 'accessing' }
JinjaNamespaceNode >> mode: aSymbol [
	"I can only be set."

	
]

{ #category : 'accessing' }
JinjaNamespaceNode >> name [

	^ name
]

{ #category : 'accessing' }
JinjaNamespaceNode >> name: anObject [

	name := anObject
]

{ #category : 'running' }
JinjaNamespaceNode >> store: aValue in: aFrame [

	(reference storedValueIn: aFrame) at: attribute put: aValue
]

{ #category : 'accessing' }
JinjaNamespaceNode >> targetNames [

	^ #(  )
]
