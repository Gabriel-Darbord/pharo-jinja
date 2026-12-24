"
I am a filter that got arguments it cannot use.
"
Class {
	#name : 'JinjaFilterArgumentError',
	#superclass : 'JinjaRuntimeError',
	#category : 'Jinja-Errors',
	#package : 'Jinja',
	#tag : 'Errors'
}

{ #category : 'accessing' }
JinjaFilterArgumentError class >> pythonName [

	^ 'FilterArgumentError'
]
