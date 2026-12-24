"
I am `{""a"": 1}`.
"
Class {
	#name : 'JinjaDictNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'keys',
		'values',
		'hasGoodKeys'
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
	hasGoodKeys := self checkKeysIn: aScope
]

{ #category : 'binding' }
JinjaDictNode >> checkKeysIn: aScope [
	"Look at the pairs up to the first one that is not constant, as Jinja does. Answer whether their keys can be keys."

	| count |
	count := values findFirst: [ :each | each isConstant not ].
	^ aScope
		  checkConstants: (count = 0
				   ifTrue: [ keys ]
				   ifFalse: [ keys first: count - 1 ])
		  with: [ :each :run | each jinjaType keyOf: each ]
]

{ #category : 'enumerating' }
JinjaDictNode >> childrenDo: aBlock [

	keys with: values do: [ :key :value |
			aBlock value: key.
			aBlock value: value ]
]

{ #category : 'initialization' }
JinjaDictNode >> initialize [

	super initialize.
	hasGoodKeys := true
]

{ #category : 'testing' }
JinjaDictNode >> isConstant [
	"With a key that can not be one I have no value, and that is an error only when somebody asks for it."

	^ hasGoodKeys and: [ self hasConstantParts ]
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
	"All keys and values are computed before the first key is looked at, so an error in one of them comes before a key that can not be one."

	| pairs dictionary |
	pairs := keys with: values collect: [ :key :value |
			         | computed |
			         computed := key valueIn: aFrame.
			         computed -> (value valueIn: aFrame) ].
	dictionary := JinjaDict new.
	pairs do: [ :each |
			aFrame run tick.
			dictionary at: each key put: each value ].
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
