"
I am `{% from ""forms.html"" import field, label as text %}`. My `names` are associations from the name in the other template to the one in mine.
"
Class {
	#name : 'JinjaFromImportNode',
	#superclass : 'JinjaTemplateUseNode',
	#instVars : [
		'names',
		'isTopLevel'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaFromImportNode >> bindIn: aScope [

	isTopLevel := aScope isTopLevel.
	self bindTemplateIn: aScope.
	names := names collect: [ :each | each key -> (each value bindTargetIn: aScope) ].
	^ { self }
]

{ #category : 'binding' }
JinjaFromImportNode >> gatherIn: aSymbols [

	template gatherIn: aSymbols.
	names do: [ :each | each value gatherIn: aSymbols ]
]

{ #category : 'accessing' }
JinjaFromImportNode >> names [

	^ names
]

{ #category : 'accessing' }
JinjaFromImportNode >> names: anObject [

	names := anObject
]

{ #category : 'running' }
JinjaFromImportNode >> runIn: aFrame [

	| module |
	module := self moduleIn: aFrame.
	names do: [ :each |
			| value |
			value := module attribute: each key in: aFrame run.
			value == JinjaMissing ifTrue: [ value := self undefinedNamed: each key of: module in: aFrame run ].
			each value store: value in: aFrame.
			isTopLevel ifTrue: [ aFrame context setImported: each value name to: value ] ].
	^ nil
]

{ #category : 'running' }
JinjaFromImportNode >> undefinedNamed: aString of: aModule in: aRun [

	^ aRun environment undefinedClass
		  hint: ('the template {1} (imported on {2}) does not export the requested name {3}' format: {
					   (aRun printOf: aModule name).
					   (aRun positionOf: self).
					   (JinjaText quote: aString) })
		  object: JinjaMissing
		  name: aString
]
