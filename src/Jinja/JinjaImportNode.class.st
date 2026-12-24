"
I am `{% import ""forms.html"" as forms %}`.
"
Class {
	#name : 'JinjaImportNode',
	#superclass : 'JinjaTemplateUseNode',
	#instVars : [
		'target',
		'isTopLevel'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaImportNode >> bindIn: aScope [

	isTopLevel := aScope isTopLevel.
	self bindTemplateIn: aScope.
	target := target bindTargetIn: aScope.
	^ { self }
]

{ #category : 'binding' }
JinjaImportNode >> gatherIn: aSymbols [

	template gatherIn: aSymbols.
	target gatherIn: aSymbols
]

{ #category : 'running' }
JinjaImportNode >> runIn: aFrame [

	| module |
	module := self moduleIn: aFrame.
	target store: module in: aFrame.
	isTopLevel ifTrue: [ aFrame context setImported: target name to: module ].
	^ nil
]

{ #category : 'accessing' }
JinjaImportNode >> target [

	^ target
]

{ #category : 'accessing' }
JinjaImportNode >> target: anObject [

	target := anObject
]
