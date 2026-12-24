"
I am a template that tried to do what nobody allowed. JinjaPolicy says what is allowed.
"
Class {
	#name : 'JinjaSecurityError',
	#superclass : 'JinjaRuntimeError',
	#category : 'Jinja-Errors',
	#package : 'Jinja',
	#tag : 'Errors'
}

{ #category : 'accessing' }
JinjaSecurityError class >> pythonName [

	^ 'SecurityError'
]
