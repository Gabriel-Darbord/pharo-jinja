"
I am `-a` or `+a`.
"
Class {
	#name : 'JinjaSignNode',
	#superclass : 'JinjaComputedNode',
	#instVars : [
		'operator',
		'node'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaSignNode >> bindComputedIn: aScope [

	node := node bindIn: aScope.
	^ self foldedIn: aScope
]

{ #category : 'enumerating' }
JinjaSignNode >> childrenDo: aBlock [

	aBlock value: node
]

{ #category : 'accessing' }
JinjaSignNode >> node [

	^ node
]

{ #category : 'accessing' }
JinjaSignNode >> node: anObject [

	node := anObject
]

{ #category : 'accessing' }
JinjaSignNode >> operator [

	^ operator
]

{ #category : 'accessing' }
JinjaSignNode >> operator: anObject [

	operator := anObject
]

{ #category : 'running' }
JinjaSignNode >> valueIn: aFrame [

	| value |
	value := node valueIn: aFrame.
	^ operator == #-
		  ifTrue: [ value jinjaType negate: value in: aFrame run ]
		  ifFalse: [ value jinjaType plus: value in: aFrame run ]
]
