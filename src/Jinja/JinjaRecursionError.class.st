"
I am a template that calls itself too deeply. JinjaLimits says how deep it may go.
"
Class {
	#name : 'JinjaRecursionError',
	#superclass : 'JinjaPythonError',
	#category : 'Jinja-Errors',
	#package : 'Jinja',
	#tag : 'Errors'
}

{ #category : 'accessing' }
JinjaRecursionError class >> pythonName [

	^ 'RecursionError'
]
