"
I am `{% continue %}`.
"
Class {
	#name : 'JinjaContinueNode',
	#superclass : 'JinjaStatementNode',
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaContinueNode >> bindIn: aScope [

	aScope allowsBreak ifFalse: [ aScope error: '''continue'' not properly in loop' at: self ].
	^ { self }
]

{ #category : 'running' }
JinjaContinueNode >> runIn: aFrame [

	^ #continue
]
