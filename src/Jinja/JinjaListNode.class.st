"
I am `[1, 2]`.
"
Class {
	#name : 'JinjaListNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'items'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaListNode >> addTemplatesTo: aRequirements [

	items do: [ :each | each addTemplatesTo: aRequirements ]
]

{ #category : 'binding' }
JinjaListNode >> bindIn: aScope [
	"A template may change a list, so that each rendering needs a new one."

	items := items collect: [ :each | each bindIn: aScope ]
]

{ #category : 'enumerating' }
JinjaListNode >> childrenDo: aBlock [

	items do: aBlock
]

{ #category : 'testing' }
JinjaListNode >> isConstant [

	^ self hasConstantParts
]

{ #category : 'accessing' }
JinjaListNode >> items [

	^ items
]

{ #category : 'accessing' }
JinjaListNode >> items: anObject [

	items := anObject
]

{ #category : 'accessing' }
JinjaListNode >> kindName [

	^ 'list'
]

{ #category : 'running' }
JinjaListNode >> valueIn: aFrame [

	| list |
	list := JinjaList new: items size.
	1 to: items size do: [ :index | list addLast: ((items at: index) valueIn: aFrame) ].
	^ list
]
