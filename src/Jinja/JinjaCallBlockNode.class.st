"
I am `{% call dialog(""Title"") %}...{% endcall %}`: I give my body to a macro, which runs it with `caller()`.
"
Class {
	#name : 'JinjaCallBlockNode',
	#superclass : 'JinjaCallableNode',
	#instVars : [
		'call'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaCallBlockNode >> analyzeIn: aSymbols [

	arguments do: [ :each | each gatherIn: aSymbols ].
	defaults do: [ :each | each gatherIn: aSymbols ].
	body do: [ :each | each gatherIn: aSymbols ]
]

{ #category : 'binding' }
JinjaCallBlockNode >> bindIn: aScope [

	self bindBodyIn: aScope.
	call := call bindIn: aScope.
	^ { self }
]

{ #category : 'accessing' }
JinjaCallBlockNode >> call [

	^ call
]

{ #category : 'accessing' }
JinjaCallBlockNode >> call: anObject [

	call := anObject
]

{ #category : 'enumerating' }
JinjaCallBlockNode >> childrenDo: aBlock [

	aBlock value: call.
	arguments do: aBlock.
	defaults do: aBlock.
	body do: aBlock
]

{ #category : 'binding' }
JinjaCallBlockNode >> gatherIn: aSymbols [

	call gatherIn: aSymbols
]

{ #category : 'running' }
JinjaCallBlockNode >> runIn: aFrame [

	aFrame run lineNumber: lineNumber.
	aFrame run writeValue: (call valueIn: aFrame caller: (JinjaMacro of: self in: aFrame)).
	^ nil
]
