"
I read a variable of a frame around the current one, `distance` steps out.
"
Class {
	#name : 'JinjaOuterNode',
	#superclass : 'JinjaLocalNode',
	#instVars : [
		'distance'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaOuterNode >> distance [

	^ distance
]

{ #category : 'accessing' }
JinjaOuterNode >> distance: anObject [

	distance := anObject
]

{ #category : 'running' }
JinjaOuterNode >> store: aValue in: aFrame [

	super store: aValue in: (aFrame outward: distance)
]

{ #category : 'running' }
JinjaOuterNode >> storedValueIn: aFrame [

	^ super storedValueIn: (aFrame outward: distance)
]

{ #category : 'running' }
JinjaOuterNode >> valueIn: aFrame [

	^ super valueIn: (aFrame outward: distance)
]
