"
I am `{% with a = 1, b = 2 %}...{% endwith %}`.
"
Class {
	#name : 'JinjaWithNode',
	#superclass : 'JinjaStatementNode',
	#instVars : [
		'targets',
		'values',
		'body',
		'loads',
		'indexes'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaWithNode >> analyzeIn: aSymbols [

	targets do: [ :each | each gatherIn: aSymbols ].
	body do: [ :each | each gatherIn: aSymbols ]
]

{ #category : 'binding' }
JinjaWithNode >> bindIn: aScope [

	| scope |
	scope := aScope inner.
	self analyzeIn: scope symbols.
	loads := scope symbols loads.
	targets := targets collect: [ :each | each bindTargetIn: scope ].
	values := values collect: [ :each | each bindIn: aScope ].
	body := scope bindAll: body.
	indexes := scope symbols indexes.
	^ { self }
]

{ #category : 'accessing' }
JinjaWithNode >> body [

	^ body
]

{ #category : 'accessing' }
JinjaWithNode >> body: anObject [

	body := anObject
]

{ #category : 'enumerating' }
JinjaWithNode >> childrenDo: aBlock [

	targets do: aBlock.
	values do: aBlock.
	body do: aBlock
]

{ #category : 'binding' }
JinjaWithNode >> gatherIn: aSymbols [

	values do: [ :each | each gatherIn: aSymbols ]
]

{ #category : 'running' }
JinjaWithNode >> runIn: aFrame [

	| signal |
	aFrame run lineNumber: lineNumber.
	aFrame loadAll: loads.
	targets with: values do: [ :target :value | target store: (value valueIn: aFrame) in: aFrame ].
	signal := aFrame runAll: body.
	aFrame clear: indexes.
	^ signal
]

{ #category : 'accessing' }
JinjaWithNode >> targets [

	^ targets
]

{ #category : 'accessing' }
JinjaWithNode >> targets: anObject [

	targets := anObject
]

{ #category : 'accessing' }
JinjaWithNode >> values [

	^ values
]

{ #category : 'accessing' }
JinjaWithNode >> values: anObject [

	values := anObject
]
