"
I am `(1, 2)`, or the `a, b` of `{% for a, b in pairs %}`.
"
Class {
	#name : 'JinjaTupleNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'items'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaTupleNode >> addTemplatesTo: aRequirements [

	items do: [ :each | each addTemplatesTo: aRequirements ]
]

{ #category : 'binding' }
JinjaTupleNode >> bindIn: aScope [

	items := items collect: [ :each | each bindIn: aScope ].
	^ self foldedIn: aScope
]

{ #category : 'binding' }
JinjaTupleNode >> bindTargetIn: aScope [

	^ (self class at: self) items: (items collect: [ :each | each bindTargetIn: aScope ])
]

{ #category : 'running' }
JinjaTupleNode >> checkIn: aFrame [

	items do: [ :each | each checkIn: aFrame ]
]

{ #category : 'enumerating' }
JinjaTupleNode >> childrenDo: aBlock [

	items do: aBlock
]

{ #category : 'binding' }
JinjaTupleNode >> declareIn: aSymbols [

	items do: [ :each | each declareIn: aSymbols ]
]

{ #category : 'testing' }
JinjaTupleNode >> isAssignable [

	^ items allSatisfy: [ :each | each isAssignable ]
]

{ #category : 'testing' }
JinjaTupleNode >> isConstant [

	^ self hasConstantParts
]

{ #category : 'accessing' }
JinjaTupleNode >> items [

	^ items
]

{ #category : 'accessing' }
JinjaTupleNode >> items: anObject [

	items := anObject
]

{ #category : 'accessing' }
JinjaTupleNode >> kindName [

	^ 'tuple'
]

{ #category : 'accessing' }
JinjaTupleNode >> mode: aSymbol [

	items do: [ :each | each mode: aSymbol ]
]

{ #category : 'running' }
JinjaTupleNode >> store: aValue in: aFrame [
	"Give each part one element of the value."

	| values |
	values := aFrame run unpack: aValue into: items size.
	items withIndexDo: [ :each :index | each store: (values at: index) asJinjaValue in: aFrame ]
]

{ #category : 'accessing' }
JinjaTupleNode >> targetNames [

	^ (items flatCollect: [ :each | each targetNames ] as: JinjaNameSet) asArray
]

{ #category : 'running' }
JinjaTupleNode >> valueIn: aFrame [

	^ JinjaTuple new: items size streamContents: [ :stream | items do: [ :each | stream nextPut: (each valueIn: aFrame) ] ]
]
