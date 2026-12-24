"
I am an expression that takes arguments: `f(a, b=1, *more, **others)`. My `keywords` are associations from a name to a node.
"
Class {
	#name : 'JinjaInvocationNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'node',
		'arguments',
		'keywords',
		'moreArguments',
		'moreKeywords',
		'function'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JinjaInvocationNode >> add: aMapping to: associations in: aRun [

	| all |
	aMapping jinjaType isMapping ifFalse: [
			aMapping jinjaType isUndefined ifTrue: [ aMapping failIn: aRun ].
			JinjaTypeError signal: 'argument after ** must be a mapping, not ' , (aMapping jinjaType nameOf: aMapping) ].
	all := OrderedCollection withAll: associations.
	aMapping keysAndValuesDo: [ :key :value |
			aRun tick.
			key isString ifFalse: [ JinjaTypeError signal: 'keywords must be strings' ].
			(associations anySatisfy: [ :each | each key = key ]) ifTrue: [
				JinjaTypeError signal: 'got multiple values for keyword argument ' , (JinjaText quote: key) ].
			all add: key asString -> value asJinjaValue ].
	^ all asArray
]

{ #category : 'accessing' }
JinjaInvocationNode >> arguments [

	^ arguments
]

{ #category : 'accessing' }
JinjaInvocationNode >> arguments: anObject [

	arguments := anObject
]

{ #category : 'evaluating' }
JinjaInvocationNode >> argumentsIn: aFrame [

	| values |
	values := arguments collect: [ :each | each valueIn: aFrame ].
	^ moreArguments ifNil: [ values ] ifNotNil: [ values , (self elementsOf: (moreArguments valueIn: aFrame) in: aFrame run) ]
]

{ #category : 'binding' }
JinjaInvocationNode >> bindPartsIn: aScope [

	self checkKeywordsIn: aScope.
	node ifNotNil: [ node := node bindIn: aScope ].
	arguments := arguments collect: [ :each | each bindIn: aScope ].
	keywords := keywords collect: [ :each | each key -> (each value bindIn: aScope) ].
	moreArguments ifNotNil: [ moreArguments := moreArguments bindIn: aScope ].
	moreKeywords ifNotNil: [ moreKeywords := moreKeywords bindIn: aScope ]
]

{ #category : 'binding' }
JinjaInvocationNode >> checkKeywordsIn: aScope [

	| names |
	names := JinjaNameSet new.
	keywords do: [ :each |
			(names includes: each key) ifTrue: [ aScope error: 'keyword argument repeated: ' , each key at: self ].
			names add: each key ]
]

{ #category : 'enumerating' }
JinjaInvocationNode >> childrenDo: aBlock [

	node ifNotNil: [ aBlock value: node ].
	arguments do: aBlock.
	keywords do: [ :each | aBlock value: each value ].
	moreArguments ifNotNil: [ aBlock value: moreArguments ].
	moreKeywords ifNotNil: [ aBlock value: moreKeywords ]
]

{ #category : 'evaluating' }
JinjaInvocationNode >> elementsOf: aValue in: aRun [

	(aValue jinjaType isIterable: aValue) ifFalse: [
		JinjaTypeError signal: 'Value after * must be an iterable, not ' , (aValue jinjaType nameOf: aValue) ].
	^ aRun arrayFrom: aValue
]

{ #category : 'accessing' }
JinjaInvocationNode >> keywords [

	^ keywords
]

{ #category : 'accessing' }
JinjaInvocationNode >> keywords: anObject [

	keywords := anObject
]

{ #category : 'evaluating' }
JinjaInvocationNode >> keywordsIn: aFrame [
	"Answer associations from names to values."

	| values |
	values := keywords collect: [ :each | each key -> (each value valueIn: aFrame) ].
	^ moreKeywords ifNil: [ values ] ifNotNil: [ self add: (moreKeywords valueIn: aFrame) to: values in: aFrame run ]
]

{ #category : 'accessing' }
JinjaInvocationNode >> moreArguments [

	^ moreArguments
]

{ #category : 'accessing' }
JinjaInvocationNode >> moreArguments: anObject [

	moreArguments := anObject
]

{ #category : 'accessing' }
JinjaInvocationNode >> moreKeywords [

	^ moreKeywords
]

{ #category : 'accessing' }
JinjaInvocationNode >> moreKeywords: anObject [

	moreKeywords := anObject
]

{ #category : 'accessing' }
JinjaInvocationNode >> node [

	^ node
]

{ #category : 'accessing' }
JinjaInvocationNode >> node: anObject [

	node := anObject
]
