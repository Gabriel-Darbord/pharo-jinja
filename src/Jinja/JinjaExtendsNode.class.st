"
I am `{% extends ""base.html"" %}`.
"
Class {
	#name : 'JinjaExtendsNode',
	#superclass : 'JinjaStatementNode',
	#instVars : [
		'template',
		'isFirst',
		'isLast'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaExtendsNode >> addRequirementsTo: aRequirements [

	template addTemplatesTo: aRequirements
]

{ #category : 'binding' }
JinjaExtendsNode >> bindIn: aScope [

	isLast := false.
	aScope isTopLevel ifFalse: [ aScope error: 'cannot use extend from a non top-level scope' at: self ].
	isFirst := aScope binder extendsCount = 0.
	isLast := isFirst not and: [ aScope binder hasKnownExtends ].
	isLast ifTrue: [ ^ { self } ].
	template := template bindIn: aScope.
	aScope binder noteExtendsIn: aScope.
	^ { self }
]

{ #category : 'enumerating' }
JinjaExtendsNode >> childrenDo: aBlock [

	aBlock value: template
]

{ #category : 'testing' }
JinjaExtendsNode >> endsBody [

	^ isLast
]

{ #category : 'testing' }
JinjaExtendsNode >> isExtends [

	^ true
]

{ #category : 'running' }
JinjaExtendsNode >> runIn: aFrame [

	| parent |
	aFrame run lineNumber: lineNumber.
	(isLast or: [ aFrame parentTemplate isNotNil ]) ifTrue: [ JinjaRuntimeError signal: 'extended multiple times' ].
	parent := aFrame run templateFor: (template valueIn: aFrame).
	aFrame parentTemplate: parent.
	aFrame context addBlocksOf: parent.
	^ nil
]

{ #category : 'accessing' }
JinjaExtendsNode >> template [

	^ template
]

{ #category : 'accessing' }
JinjaExtendsNode >> template: anObject [

	template := anObject
]
