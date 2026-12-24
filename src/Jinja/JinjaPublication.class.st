"
I tell others about the variables that a tag has set. `places` associates each name with its place in the frame.

I am for the top of a template: the context gets the variables, and a template that imports this one sees those whose name does not start with an underscore. My subclasses are for loops and blocks.
"
Class {
	#name : 'JinjaPublication',
	#superclass : 'Object',
	#instVars : [
		'places'
	],
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'instance creation' }
JinjaPublication class >> of: names in: aScope [

	^ self new setPlaces: (names collect: [ :each | each -> (aScope indexOf: each) ])
]

{ #category : 'running' }
JinjaPublication >> publishFrom: aFrame [

	places do: [ :each | aFrame context setVariable: each key to: (aFrame at: each value) ]
]

{ #category : 'initialization' }
JinjaPublication >> setPlaces: anArray [

	places := anArray
]
