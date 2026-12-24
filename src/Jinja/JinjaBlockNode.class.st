"
I am `{% block title %}...{% endblock %}`, which a template that extends mine can replace.
"
Class {
	#name : 'JinjaBlockNode',
	#superclass : 'JinjaStatementNode',
	#instVars : [
		'name',
		'body',
		'isScoped',
		'isRequired',
		'variables'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaBlockNode >> bindIn: aScope [
	"The body is a routine that the binder makes. I only run what the context has under my name."

	isScoped ifTrue: [ variables := aScope visibleVariables ].
	^ (aScope isTopLevel and: [ aScope binder extendsCount > 0 ])
		  ifTrue: [ aScope unlessExtended: { self } ]
		  ifFalse: [ { self } ]
]

{ #category : 'accessing' }
JinjaBlockNode >> body [

	^ body
]

{ #category : 'accessing' }
JinjaBlockNode >> body: anObject [

	body := anObject
]

{ #category : 'enumerating' }
JinjaBlockNode >> childrenDo: aBlock [

	body do: aBlock
]

{ #category : 'binding' }
JinjaBlockNode >> collectUndeclared: names into: found [
	"What a block reads and sets is its own."

	
]

{ #category : 'binding' }
JinjaBlockNode >> gatherIn: aSymbols [
	"What a block reads and sets is its own."

	
]

{ #category : 'testing' }
JinjaBlockNode >> isNamedBlock [

	^ true
]

{ #category : 'accessing' }
JinjaBlockNode >> isRequired [

	^ isRequired
]

{ #category : 'accessing' }
JinjaBlockNode >> isRequired: anObject [

	isRequired := anObject
]

{ #category : 'accessing' }
JinjaBlockNode >> isScoped [

	^ isScoped
]

{ #category : 'accessing' }
JinjaBlockNode >> isScoped: anObject [

	isScoped := anObject
]

{ #category : 'accessing' }
JinjaBlockNode >> name [

	^ name
]

{ #category : 'accessing' }
JinjaBlockNode >> name: anObject [

	name := anObject
]

{ #category : 'running' }
JinjaBlockNode >> runIn: aFrame [

	| context routines |
	aFrame run lineNumber: lineNumber.
	context := aFrame context.
	routines := context blocks at: name.
	(isRequired and: [ routines size <= 1 ]) ifTrue: [
		JinjaRuntimeError signal: ('Required block {1} not found' format: { (JinjaText quote: name) }) ].
	isScoped ifTrue: [ context := context derivedWith: (variables valuesIn: aFrame) ].
	aFrame run perform: routines first context: context outer: nil.
	^ nil
]
