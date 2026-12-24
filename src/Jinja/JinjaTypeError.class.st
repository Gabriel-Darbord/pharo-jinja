"
I am an operation on a value of the wrong type, or a call with the wrong arguments.
"
Class {
	#name : 'JinjaTypeError',
	#superclass : 'JinjaPythonError',
	#category : 'Jinja-Errors',
	#package : 'Jinja',
	#tag : 'Errors'
}

{ #category : 'accessing' }
JinjaTypeError class >> pythonName [

	^ 'TypeError'
]
