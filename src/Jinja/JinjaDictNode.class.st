"
I am `{""a"": 1}`.
"
Class {
	#name : 'JinjaDictNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'keys',
		'values'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaDictNode >> bindIn: aScope [
	"A template may change a dictionary, so that each rendering needs a new one."

	keys := keys collect: [ :each | each bindIn: aScope ].
	values := values collect: [ :each | each bindIn: aScope ].
	self checkKeysIn: aScope
]

{ #category : 'binding' }
JinjaDictNode >> checkKeysIn: aScope [
	"Jinja computes the pairs before the template is rendered, up to the first one that is not constant."

	| pairs |
	pairs := OrderedCollection new.
	keys with: values do: [ :key :value |
			value isConstant ifFalse: [ ^ aScope checkConstants: pairs with: [ :each :run | each jinjaType keyOf: each ] ].
			pairs addLast: key ].
	aScope checkConstants: pairs with: [ :each :run | each jinjaType keyOf: each ]
]

{ #category : 'enumerating' }
JinjaDictNode >> childrenDo: aBlock [

	keys with: values do: [ :key :value |
			aBlock value: key.
			aBlock value: value ]
]

{ #category : 'testing' }
JinjaDictNode >> isConstant [

	^ self hasConstantParts
]

{ #category : 'accessing' }
JinjaDictNode >> keys [

	^ keys
]

{ #category : 'accessing' }
JinjaDictNode >> keys: anObject [

	keys := anObject
]

{ #category : 'accessing' }
JinjaDictNode >> kindName [

	^ 'dict'
]

{ #category : 'running' }
JinjaDictNode >> valueIn: aFrame [

	| dictionary |
	dictionary := JinjaDict new.
	keys with: values do: [ :key :value |
			| computed |
			computed := key valueIn: aFrame.
			dictionary at: computed put: (value valueIn: aFrame) ].
	^ dictionary
]

{ #category : 'accessing' }
JinjaDictNode >> values [

	^ values
]

{ #category : 'accessing' }
JinjaDictNode >> values: anObject [

	values := anObject
]
