"
I send the message of a built-in filter or test, whose arguments the binder has already put in order, defaults included. A filter that is called with `*` or `**`, or that belongs to the user, stays a `JinjaFilterNode`.
"
Class {
	#name : 'JinjaDirectNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'selector',
		'arguments'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaDirectNode >> arguments [

	^ arguments
]

{ #category : 'accessing' }
JinjaDirectNode >> arguments: anObject [

	arguments := anObject
]

{ #category : 'binding' }
JinjaDirectNode >> bindIn: aScope [
	"The binder made me, and my parts are bound already."

	
]

{ #category : 'enumerating' }
JinjaDirectNode >> childrenDo: aBlock [

	arguments do: aBlock
]

{ #category : 'evaluating' }
JinjaDirectNode >> receiverIn: aContext [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JinjaDirectNode >> selector [

	^ selector
]

{ #category : 'accessing' }
JinjaDirectNode >> selector: anObject [

	selector := anObject
]

{ #category : 'running' }
JinjaDirectNode >> valueIn: aFrame [

	| values |
	values := Array new: arguments size.
	1 to: values size do: [ :index | values at: index put: ((arguments at: index) valueIn: aFrame) ].
	aFrame run tick.
	^ (self receiverIn: aFrame context) perform: selector withArguments: values
]
