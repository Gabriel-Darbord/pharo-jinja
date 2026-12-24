"
I compute with two values as an operator of Python does. I ask the `JinjaType` of the left value first, then the one of the right value, and signal a `JinjaTypeError` when none of them knows what to do.
"
Class {
	#name : 'JinjaOperator',
	#superclass : 'Object',
	#instVars : [
		'symbol',
		'selector',
		'reflectedSelector'
	],
	#classVars : [
		'Operators'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'accessing' }
JinjaOperator class >> for: aSymbol [

	^ self operators at: aSymbol
]

{ #category : 'private' }
JinjaOperator class >> operators [

	^ Operators ifNil: [
			  Operators := Dictionary new.
			  #( #+ #add:with:in: #reflectedAdd:with:in: #- #subtract:with:in: #reflected:with:in: #* #multiply:with:in: #reflectedMultiply:with:in:
			     #/ #divide:with:in: #reflected:with:in: #'//' #floorDivide:with:in: #reflected:with:in: #% #modulo:with:in:
			     #reflected:with:in: #'**' #power:with:in: #reflected:with:in: ) groupsOf: 3 atATimeDo: [ :symbol :selector :reflected |
				  Operators at: symbol put: (self new setSymbol: symbol selector: selector reflectedSelector: reflected) ].
			  Operators ]
]

{ #category : 'computing' }
JinjaOperator >> apply: aValue with: anotherValue in: aRun [

	| result |
	result := aValue jinjaType
		          perform: selector
		          with: aValue
		          with: anotherValue
		          with: aRun.
	result == JinjaMissing ifFalse: [ ^ result ].
	result := anotherValue jinjaType
		          perform: reflectedSelector
		          with: anotherValue
		          with: aValue
		          with: aRun.
	result == JinjaMissing ifTrue: [ self refuse: aValue with: anotherValue ].
	^ result
]

{ #category : 'computing' }
JinjaOperator >> refuse: aValue with: anotherValue [

	| type anotherType message |
	type := aValue jinjaType.
	anotherType := anotherValue jinjaType.
	symbol = #+ ifTrue: [ message := type refusalToAdd: anotherValue ].
	symbol = #* ifTrue: [
		message := (type refusalToMultiplyWith: anotherValue) ifNil: [ anotherType refusalToMultiplyWith: aValue ] ].
	JinjaTypeError signal: (message ifNil: [
			 'unsupported operand type(s) for {1}: {2} and {3}' format: {
					 symbol.
					 (JinjaText quote: (type nameOf: aValue)).
					 (JinjaText quote: (anotherType nameOf: anotherValue)) } ])
]

{ #category : 'initialization' }
JinjaOperator >> setSymbol: aSymbol selector: aSelector reflectedSelector: anotherSelector [

	symbol := aSymbol.
	selector := aSelector.
	reflectedSelector := anotherSelector
]

{ #category : 'accessing' }
JinjaOperator >> symbol [

	^ symbol
]
