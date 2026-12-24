"
I keep the variables that are set in a loop for the functions called there that ask for the context.
"
Class {
	#name : 'JinjaLoopPublication',
	#superclass : 'JinjaPublication',
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'running' }
JinjaLoopPublication >> publishFrom: aFrame [

	places do: [ :each | aFrame noteLoopVariable: each key value: (aFrame at: each value) ]
]
