"
I do nothing: the variables are only seen in the scope that sets them.
"
Class {
	#name : 'JinjaNoPublication',
	#superclass : 'JinjaPublication',
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'running' }
JinjaNoPublication >> publishFrom: aFrame [
	"Nobody else may see the variables."

	
]
