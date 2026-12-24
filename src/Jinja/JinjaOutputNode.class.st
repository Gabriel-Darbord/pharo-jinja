"
I print text and values: `Hello {{ name }}`, or `{% print name %}`.
"
Class {
	#name : 'JinjaOutputNode',
	#superclass : 'JinjaStatementNode',
	#instVars : [
		'nodes'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaOutputNode >> bindIn: aScope [

	| parts |
	(aScope checksExtends and: [ aScope binder hasKnownExtends ]) ifTrue: [ ^ #(  ) ].
	parts := self joined: (nodes collect: [ :each | aScope outputOf: (each bindIn: aScope) ]).
	^ aScope checksExtends
		  ifTrue: [ aScope unlessExtended: parts ]
		  ifFalse: [ parts ]
]

{ #category : 'enumerating' }
JinjaOutputNode >> childrenDo: aBlock [

	nodes do: aBlock
]

{ #category : 'testing' }
JinjaOutputNode >> isBlank [

	^ nodes allSatisfy: [ :each | each isBlank ]
]

{ #category : 'private' }
JinjaOutputNode >> joined: parts [
	"Answer the parts with the texts that follow each other made into one."

	| result |
	result := OrderedCollection new.
	parts do: [ :each |
			(result isNotEmpty and: [ each isData and: [ result last isData ] ])
				ifTrue: [ result add: (result removeLast followedBy: each) ]
				ifFalse: [ result add: each ] ].
	^ result asArray
]

{ #category : 'accessing' }
JinjaOutputNode >> nodes [

	^ nodes
]

{ #category : 'accessing' }
JinjaOutputNode >> nodes: anObject [

	nodes := anObject
]
