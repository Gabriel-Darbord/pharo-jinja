"
I am a mistake that shows only when the template is rendered.
"
Class {
	#name : 'JinjaRuntimeError',
	#superclass : 'JinjaError',
	#category : 'Jinja-Errors',
	#package : 'Jinja',
	#tag : 'Errors'
}

{ #category : 'accessing' }
JinjaRuntimeError class >> pythonName [

	^ 'TemplateRuntimeError'
]
