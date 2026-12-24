"
I keep the variables that are set in a block for the functions called there that ask for the context.
"
Class {
	#name : 'JinjaBlockPublication',
	#superclass : 'JinjaPublication',
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'running' }
JinjaBlockPublication >> publishFrom: aFrame [

	places do: [ :each | aFrame noteBlockVariable: each key value: (aFrame at: each value) ]
]
