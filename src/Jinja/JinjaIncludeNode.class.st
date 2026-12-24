"
I am `{% include ""footer.html"" %}`.
"
Class {
	#name : 'JinjaIncludeNode',
	#superclass : 'JinjaTemplateUseNode',
	#instVars : [
		'ignoresMissing'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaIncludeNode >> bindIn: aScope [

	self bindTemplateIn: aScope.
	^ { self }
]

{ #category : 'accessing' }
JinjaIncludeNode >> ignoresMissing [

	^ ignoresMissing
]

{ #category : 'accessing' }
JinjaIncludeNode >> ignoresMissing: anObject [

	ignoresMissing := anObject
]

{ #category : 'running' }
JinjaIncludeNode >> runIn: aFrame [

	| run used |
	run := aFrame run.
	run lineNumber: lineNumber.
	used := self usedTemplateIn: aFrame.
	used ifNil: [ ^ nil ].
	withContext
		ifTrue: [ run perform: used root context: (used newContextIn: run sharing: (self sharedVariablesIn: aFrame)) outer: nil ]
		ifFalse: [ run write: (run moduleOf: used) text ].
	^ nil
]

{ #category : 'running' }
JinjaIncludeNode >> usedTemplateIn: aFrame [
	"Answer nil when there is no such template and that is allowed. An error inside of the template is still one."

	| value |
	value := template valueIn: aFrame.
	^ [ aFrame run firstTemplateFor: value ]
		  on: JinjaTemplateNotFound
		  do: [ :error |
				  ignoresMissing
					  ifTrue: [ nil ]
					  ifFalse: [ error pass ] ]
]
