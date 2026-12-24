"
I am `{% autoescape true %}...{% endautoescape %}`.
"
Class {
	#name : 'JinjaAutoescapeNode',
	#superclass : 'JinjaStatementNode',
	#instVars : [
		'value',
		'body',
		'loads',
		'indexes'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaAutoescapeNode >> bindIn: aScope [

	| scope |
	scope := aScope inner.
	self analyzeIn: scope symbols.
	loads := scope loads.
	value := scope computing: [ :computing | value bindIn: computing ].
	value isConstant
		ifTrue: [ scope isEscaping: (scope binder isTrue: value) ]
		ifFalse: [ scope isVolatile: true ].
	body := scope bindAll: body.
	indexes := scope symbols indexes.
	^ { self }
]

{ #category : 'accessing' }
JinjaAutoescapeNode >> body [

	^ body
]

{ #category : 'accessing' }
JinjaAutoescapeNode >> body: anObject [

	body := anObject
]

{ #category : 'enumerating' }
JinjaAutoescapeNode >> childrenDo: aBlock [

	aBlock value: value.
	body do: aBlock
]

{ #category : 'binding' }
JinjaAutoescapeNode >> gatherIn: aSymbols [
	"All my names belong to a scope of mine."

	
]

{ #category : 'running' }
JinjaAutoescapeNode >> runIn: aFrame [

	| escaping saved signal |
	aFrame run lineNumber: lineNumber.
	aFrame loadAll: loads.
	escaping := aFrame escaping.
	saved := escaping isActive.
	escaping isActive: (aFrame run isTrue: (value valueIn: aFrame)).
	signal := aFrame runAll: body.
	escaping isActive: saved.
	aFrame clear: indexes.
	^ signal
]

{ #category : 'evaluating' }
JinjaAutoescapeNode >> value [

	^ value
]

{ #category : 'accessing' }
JinjaAutoescapeNode >> value: anObject [

	value := anObject
]
