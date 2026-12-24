"
I am `{% if a %}...{% elif b %}...{% else %}...{% endif %}`. Each `elif` is a node of my class in `alternatives`.
"
Class {
	#name : 'JinjaIfNode',
	#superclass : 'JinjaStatementNode',
	#instVars : [
		'test',
		'body',
		'alternatives',
		'otherwise'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaIfNode >> alternatives [

	^ alternatives
]

{ #category : 'accessing' }
JinjaIfNode >> alternatives: anObject [

	alternatives := anObject
]

{ #category : 'binding' }
JinjaIfNode >> bindIn: aScope [

	| scope |
	scope := aScope soft.
	test := test bindIn: scope.
	body := scope bindAll: body.
	alternatives := scope bindAll: alternatives.
	otherwise := scope bindAll: otherwise.
	^ { self }
]

{ #category : 'accessing' }
JinjaIfNode >> body [

	^ body
]

{ #category : 'accessing' }
JinjaIfNode >> body: anObject [

	body := anObject
]

{ #category : 'enumerating' }
JinjaIfNode >> childrenDo: aBlock [

	aBlock value: test.
	body do: aBlock.
	alternatives do: aBlock.
	otherwise do: aBlock
]

{ #category : 'binding' }
JinjaIfNode >> gatherIn: aSymbols [

	test gatherIn: aSymbols.
	aSymbols merge: ({
			 body.
			 alternatives.
			 otherwise } collect: [ :nodes |
				 | branch |
				 branch := aSymbols branch.
				 nodes do: [ :each | each gatherIn: branch ].
				 branch ])
]

{ #category : 'running' }
JinjaIfNode >> isChosenIn: aFrame [

	| value |
	aFrame run lineNumber: lineNumber.
	value := test valueIn: aFrame.
	value == true ifTrue: [ ^ true ].
	value == false ifTrue: [ ^ false ].
	^ aFrame run isTrue: value
]

{ #category : 'accessing' }
JinjaIfNode >> otherwise [

	^ otherwise
]

{ #category : 'accessing' }
JinjaIfNode >> otherwise: anObject [

	otherwise := anObject
]

{ #category : 'running' }
JinjaIfNode >> runIn: aFrame [

	(self isChosenIn: aFrame) ifTrue: [ ^ aFrame runAll: body ].
	1 to: alternatives size do: [ :index |
			| each |
			each := alternatives at: index.
			(each isChosenIn: aFrame) ifTrue: [ ^ aFrame runAll: each body ] ].
	^ aFrame runAll: otherwise
]

{ #category : 'accessing' }
JinjaIfNode >> test [

	^ test
]

{ #category : 'accessing' }
JinjaIfNode >> test: anObject [

	test := anObject
]
