"
I am `a ~ b ~ c`.
"
Class {
	#name : 'JinjaConcatenationNode',
	#superclass : 'JinjaComputedNode',
	#instVars : [
		'nodes',
		'isEscaping'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaConcatenationNode >> bindComputedIn: aScope [
	"Jinja joins constant parts as plain strings, and a value that is safe stays safe only when it is joined during the rendering."

	isEscaping := false.
	nodes := nodes collect: [ :each | each bindIn: aScope ].
	aScope checkConstants: nodes with: [ :value :run | run textOf: value ].
	self hasConstantParts ifTrue: [
			| folded |
			folded := aScope fold: self.
			folded isConstant ifTrue: [ ^ folded ] ].
	isEscaping := aScope isEscaping and: [ aScope isVolatile not ]
]

{ #category : 'enumerating' }
JinjaConcatenationNode >> childrenDo: aBlock [

	nodes do: aBlock
]

{ #category : 'accessing' }
JinjaConcatenationNode >> kindName [

	^ 'concat'
]

{ #category : 'accessing' }
JinjaConcatenationNode >> nodes [

	^ nodes
]

{ #category : 'accessing' }
JinjaConcatenationNode >> nodes: anObject [

	nodes := anObject
]

{ #category : 'running' }
JinjaConcatenationNode >> valueIn: aFrame [

	| run values |
	run := aFrame run.
	values := nodes collect: [ :each | each valueIn: aFrame ].
	^ isEscaping
		  ifTrue: [ run joinMarkup: values ]
		  ifFalse: [ run join: (values collect: [ :each | run textOf: each ]) ]
]
