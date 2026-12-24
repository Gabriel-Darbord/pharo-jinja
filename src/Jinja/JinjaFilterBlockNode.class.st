"
I am `{% filter upper %}...{% endfilter %}`.
"
Class {
	#name : 'JinjaFilterBlockNode',
	#superclass : 'JinjaStatementNode',
	#instVars : [
		'filter',
		'body',
		'loads',
		'indexes',
		'index'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaFilterBlockNode >> bindIn: aScope [

	| scope captured |
	scope := aScope inner.
	self analyzeIn: scope symbols.
	loads := scope symbols loads.
	body := scope bindAll: body.
	captured := scope capturedFor: self.
	index := captured index.
	filter := (filter withSource: captured) bindIn: scope.
	indexes := scope symbols indexes.
	^ { self }
]

{ #category : 'accessing' }
JinjaFilterBlockNode >> body [

	^ body
]

{ #category : 'accessing' }
JinjaFilterBlockNode >> body: anObject [

	body := anObject
]

{ #category : 'enumerating' }
JinjaFilterBlockNode >> childrenDo: aBlock [

	body do: aBlock.
	aBlock value: filter
]

{ #category : 'accessing' }
JinjaFilterBlockNode >> filter [

	^ filter
]

{ #category : 'accessing' }
JinjaFilterBlockNode >> filter: anObject [

	filter := anObject
]

{ #category : 'binding' }
JinjaFilterBlockNode >> gatherIn: aSymbols [

	filter gatherIn: aSymbols
]

{ #category : 'running' }
JinjaFilterBlockNode >> runIn: aFrame [

	| run signal text |
	run := aFrame run.
	aFrame loadAll: loads.
	text := run capture: [ signal := aFrame runAll: body ].
	signal ifNotNil: [ ^ signal ].
	aFrame at: index put: text.
	run lineNumber: lineNumber.
	run writeValue: (filter valueIn: aFrame).
	aFrame clear: indexes.
	^ nil
]
