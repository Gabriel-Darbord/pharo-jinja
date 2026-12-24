"
I read the text that the body of a `filter` or `set` block has written. A filter gets it from me.
"
Class {
	#name : 'JinjaCapturedNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'index',
		'isEscaping',
		'isVolatile'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaCapturedNode >> bindIn: aScope [

	
]

{ #category : 'accessing' }
JinjaCapturedNode >> index [

	^ index
]

{ #category : 'accessing' }
JinjaCapturedNode >> index: anObject [

	index := anObject
]

{ #category : 'accessing' }
JinjaCapturedNode >> isEscaping [

	^ isEscaping
]

{ #category : 'accessing' }
JinjaCapturedNode >> isEscaping: anObject [

	isEscaping := anObject
]

{ #category : 'accessing' }
JinjaCapturedNode >> isVolatile [

	^ isVolatile
]

{ #category : 'accessing' }
JinjaCapturedNode >> isVolatile: anObject [

	isVolatile := anObject
]

{ #category : 'running' }
JinjaCapturedNode >> valueIn: aFrame [

	| text |
	text := aFrame at: index.
	^ (isVolatile
		   ifTrue: [ aFrame escapes ]
		   ifFalse: [ isEscaping ])
		  ifTrue: [ JinjaMarkup on: text ]
		  ifFalse: [ text ]
]
