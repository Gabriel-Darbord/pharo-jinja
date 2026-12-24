"
I copy the variable of an outer scope that has the same name. `source` is that variable, and `distance` the number of frames between.
"
Class {
	#name : 'JinjaCopyLoad',
	#superclass : 'JinjaLoad',
	#instVars : [
		'source',
		'distance'
	],
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'running' }
JinjaCopyLoad >> loadIn: aFrame [

	aFrame at: index put: ((aFrame outward: distance) at: source index)
]

{ #category : 'initialization' }
JinjaCopyLoad >> source: aVariable from: aRoutine [

	source := aVariable.
	distance := aVariable distanceFrom: aRoutine
]
