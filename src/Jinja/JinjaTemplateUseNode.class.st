"
I am a node that uses another template. The other one sees my variables when I am `with context`.
"
Class {
	#name : 'JinjaTemplateUseNode',
	#superclass : 'JinjaStatementNode',
	#instVars : [
		'template',
		'withContext',
		'locals'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaTemplateUseNode >> addRequirementsTo: aRequirements [

	template addTemplatesTo: aRequirements
]

{ #category : 'binding' }
JinjaTemplateUseNode >> bindTemplateIn: aScope [

	withContext ifTrue: [ locals := aScope localsFor: self ].
	template := template bindIn: aScope
]

{ #category : 'enumerating' }
JinjaTemplateUseNode >> childrenDo: aBlock [

	aBlock value: template
]

{ #category : 'running' }
JinjaTemplateUseNode >> moduleIn: aFrame [

	| used run |
	run := aFrame run.
	run lineNumber: lineNumber.
	used := run templateFor: (template valueIn: aFrame).
	^ withContext
		  ifTrue: [ run moduleOf: used in: (used newContextIn: run sharing: (self sharedVariablesIn: aFrame)) ]
		  ifFalse: [ run moduleOf: used ]
]

{ #category : 'running' }
JinjaTemplateUseNode >> sharedVariablesIn: aFrame [
	"Answer all variables that I can see, for the other template."

	^ aFrame context allVariables copy
		  addAll: (aFrame valuesOf: locals);
		  yourself
]

{ #category : 'accessing' }
JinjaTemplateUseNode >> template [

	^ template
]

{ #category : 'accessing' }
JinjaTemplateUseNode >> template: anObject [

	template := anObject
]

{ #category : 'accessing' }
JinjaTemplateUseNode >> withContext [

	^ withContext
]

{ #category : 'accessing' }
JinjaTemplateUseNode >> withContext: anObject [

	withContext := anObject
]
