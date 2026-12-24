"
I read or set a variable of the current frame. The binder makes me from a `JinjaNameNode`.
"
Class {
	#name : 'JinjaLocalNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'name',
		'index'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'running' }
JinjaLocalNode >> checkIn: aFrame [
	"A name can always be set."

	
]

{ #category : 'accessing' }
JinjaLocalNode >> index [

	^ index
]

{ #category : 'accessing' }
JinjaLocalNode >> index: anObject [

	index := anObject
]

{ #category : 'accessing' }
JinjaLocalNode >> name [

	^ name
]

{ #category : 'accessing' }
JinjaLocalNode >> name: anObject [

	name := anObject
]

{ #category : 'printing' }
JinjaLocalNode >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: name;
		nextPut: $)
]

{ #category : 'running' }
JinjaLocalNode >> store: aValue in: aFrame [

	aFrame at: index put: aValue
]

{ #category : 'running' }
JinjaLocalNode >> storedValueIn: aFrame [
	"Answer the value, or JinjaMissing."

	^ aFrame at: index
]

{ #category : 'running' }
JinjaLocalNode >> valueIn: aFrame [

	| value |
	value := aFrame at: index.
	^ value == JinjaMissing
		  ifTrue: [ aFrame run undefinedNamed: name ]
		  ifFalse: [ value ]
]
