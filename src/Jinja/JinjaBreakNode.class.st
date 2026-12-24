"
I am `{% break %}`.
"
Class {
	#name : 'JinjaBreakNode',
	#superclass : 'JinjaStatementNode',
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaBreakNode >> bindIn: aScope [

	aScope allowsBreak ifFalse: [ aScope error: '''break'' outside loop' at: self ].
	^ { self }
]

{ #category : 'running' }
JinjaBreakNode >> runIn: aFrame [

	^ #break
]
