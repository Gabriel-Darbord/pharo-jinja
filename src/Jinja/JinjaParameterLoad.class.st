"
I do nothing: the variable is a parameter, or the target of a loop, and gets its value from there.
"
Class {
	#name : 'JinjaParameterLoad',
	#superclass : 'JinjaLoad',
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'testing' }
JinjaParameterLoad >> isParameter [

	^ true
]

{ #category : 'running' }
JinjaParameterLoad >> loadIn: aFrame [
	"The value is there already."

	
]
