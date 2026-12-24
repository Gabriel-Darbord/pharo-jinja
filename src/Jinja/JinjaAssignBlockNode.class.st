"
I am `{% set a %}...{% endset %}`.
"
Class {
	#name : 'JinjaAssignBlockNode',
	#superclass : 'JinjaStatementNode',
	#instVars : [
		'target',
		'filter',
		'body',
		'loads',
		'indexes',
		'index',
		'publication'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaAssignBlockNode >> analyzeIn: aSymbols [

	body do: [ :each | each gatherIn: aSymbols ]
]

{ #category : 'binding' }
JinjaAssignBlockNode >> bindIn: aScope [

	| scope captured |
	scope := aScope inner.
	scope checksExtends: false.
	self analyzeIn: scope symbols.
	filter ifNotNil: [ filter gatherIn: scope symbols ].
	loads := scope symbols loads.
	body := scope bindAll: body.
	captured := scope capturedFor: self.
	index := captured index.
	filter := filter ifNil: [ captured ] ifNotNil: [ (filter withSource: captured) bindIn: scope ].
	indexes := scope symbols indexes.
	publication := aScope publicationOf: target targetNames.
	target := target bindTargetIn: aScope.
	^ { self }
]

{ #category : 'accessing' }
JinjaAssignBlockNode >> body [

	^ body
]

{ #category : 'accessing' }
JinjaAssignBlockNode >> body: anObject [

	body := anObject
]

{ #category : 'enumerating' }
JinjaAssignBlockNode >> childrenDo: aBlock [

	aBlock value: target.
	filter ifNotNil: [ aBlock value: filter ].
	body do: aBlock
]

{ #category : 'accessing' }
JinjaAssignBlockNode >> filter [

	^ filter
]

{ #category : 'accessing' }
JinjaAssignBlockNode >> filter: anObject [

	filter := anObject
]

{ #category : 'binding' }
JinjaAssignBlockNode >> gatherIn: aSymbols [

	target gatherIn: aSymbols
]

{ #category : 'running' }
JinjaAssignBlockNode >> runIn: aFrame [

	| run signal text value |
	run := aFrame run.
	aFrame loadAll: loads.
	text := run capture: [ signal := aFrame runAll: body ].
	signal ifNotNil: [ ^ signal ].
	aFrame at: index put: text.
	run lineNumber: lineNumber.
	value := filter valueIn: aFrame.
	aFrame escapes ifTrue: [ value := run markupOf: value ].
	target store: value in: aFrame.
	publication publishFrom: aFrame.
	aFrame clear: indexes.
	^ nil
]

{ #category : 'accessing' }
JinjaAssignBlockNode >> target [

	^ target
]

{ #category : 'accessing' }
JinjaAssignBlockNode >> target: anObject [

	target := anObject
]
