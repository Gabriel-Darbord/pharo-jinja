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
	values := values collect: [ :each | each bindIn: aScope ]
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

{ #category : 'evaluating' }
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
