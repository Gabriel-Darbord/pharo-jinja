"
I put the arguments of a call into the order of the parameters, as Python does with positional and named arguments, and signal a `JinjaTypeError` when they do not fit.

I am made from an array: a name for a parameter that is needed, a name and a default for one that is not, `/` after those that can not be given by name, and `*args` and `**kwargs` for what is left.

```smalltalk
(JinjaSignature from: #( linecount (fill_with nil) )) bind: #( 3 ) keywords: #(  ) for: 'batch'
	""#(3 nil)""
```
"
Class {
	#name : 'JinjaSignature',
	#superclass : 'Object',
	#instVars : [
		'names',
		'defaults',
		'positionalCount',
		'takesMore',
		'takesMoreKeywords'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaSignature class >> from: anArray [

	^ self new setFrom: anArray
]

{ #category : 'private' }
JinjaSignature >> addParameter: aStringOrArray [

	aStringOrArray isString ifFalse: [
			names add: aStringOrArray first asString.
			^ defaults add: aStringOrArray second ].
	aStringOrArray = '/' ifTrue: [ ^ positionalCount := names size ].
	(aStringOrArray beginsWith: '**') ifTrue: [ ^ takesMoreKeywords := true ].
	(aStringOrArray beginsWith: '*') ifTrue: [ ^ takesMore := true ].
	names add: aStringOrArray asString.
	defaults add: JinjaMissing
]

{ #category : 'binding' }
JinjaSignature >> bind: arguments keywords: keywords for: aName [
	"Answer an array with a value for each parameter, then the other arguments, then the other named ones. The name is the one of the function, for the error."

	| values others |
	(arguments size > names size and: [ takesMore not ]) ifTrue: [
			self
				error: 'takes {1} positional arguments but {2} were given'
				with: names size
				with: arguments size
				for: aName ].
	values := OrderedCollection new.
	1 to: names size do: [ :index | values addLast: (arguments at: index ifAbsent: [ JinjaMissing ]) ].
	others := JinjaDict new.
	keywords do: [ :each |
			self
				put: each
				into: values
				others: others
				for: aName ].
	self completeDefaultsOf: values for: aName.
	takesMore ifTrue: [ values add: (JinjaTuple withAll: (arguments allButFirst: (names size min: arguments size))) ].
	takesMoreKeywords ifTrue: [ values add: others ].
	^ values asArray
]

{ #category : 'private' }
JinjaSignature >> completeDefaultsOf: values for: aName [

	values withIndexDo: [ :each :index |
			each == JinjaMissing ifTrue: [
					(defaults at: index) == JinjaMissing ifTrue: [
						self error: 'missing 1 required positional argument: {1}' with: (names at: index) for: aName ].
					values at: index put: (defaults at: index) ] ]
]

{ #category : 'errors' }
JinjaSignature >> error: aString with: anObject for: aName [

	JinjaTypeError signal: ('{1}() {2}' format: {
				 aName.
				 (aString format: { (JinjaText quote: anObject) }) })
]

{ #category : 'errors' }
JinjaSignature >> error: aString with: anInteger with: anotherInteger for: aName [

	JinjaTypeError signal: ('{1}() {2}' format: {
				 aName.
				 (aString format: {
						  anInteger.
						  anotherInteger }) })
]

{ #category : 'testing' }
JinjaSignature >> isFixed [
	"Answer whether each argument has a parameter of its own."

	^ (takesMore or: [ takesMoreKeywords ]) not
]

{ #category : 'accessing' }
JinjaSignature >> names [

	^ names
]

{ #category : 'private' }
JinjaSignature >> put: anAssociation into: values others: aDictionary for: aName [

	| index |
	index := names indexOf: anAssociation key.
	index > positionalCount ifTrue: [
			(values at: index) == JinjaMissing ifFalse: [
				self error: 'got multiple values for argument {1}' with: anAssociation key for: aName ].
			^ values at: index put: anAssociation value ].
	takesMoreKeywords ifFalse: [ self error: 'got an unexpected keyword argument {1}' with: anAssociation key for: aName ].
	aDictionary at: anAssociation key put: anAssociation value
]

{ #category : 'initialization' }
JinjaSignature >> setFrom: anArray [

	names := OrderedCollection new.
	defaults := OrderedCollection new.
	positionalCount := 0.
	takesMore := takesMoreKeywords := false.
	anArray do: [ :each | self addParameter: each ].
	names := names asArray.
	defaults := defaults asArray
]
