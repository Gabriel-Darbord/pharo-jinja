"
I write the value of `node`, escaped or not. An `autoescape` block whose value is computed decides it while the template is rendered.
"
Class {
	#name : 'JinjaVolatilePrintNode',
	#superclass : 'JinjaPrintNode',
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'running' }
JinjaVolatilePrintNode >> runIn: aFrame [

	| run value |
	run := aFrame run.
	run lineNumber: lineNumber.
	value := node valueIn: aFrame.
	run write: (aFrame escapes
			 ifTrue: [ run escapedTextOf: value ]
			 ifFalse: [ run textOf: value ]).
	^ nil
]
