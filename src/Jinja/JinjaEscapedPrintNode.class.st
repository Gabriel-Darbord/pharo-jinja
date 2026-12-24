"
I write the value of `node` as text in which `&amp;`, `<`, `>` and quotes are escaped for HTML.
"
Class {
	#name : 'JinjaEscapedPrintNode',
	#superclass : 'JinjaPrintNode',
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'running' }
JinjaEscapedPrintNode >> runIn: aFrame [

	| run |
	run := aFrame run.
	run lineNumber: lineNumber.
	run write: (run escapedTextOf: (node valueIn: aFrame)).
	^ nil
]
