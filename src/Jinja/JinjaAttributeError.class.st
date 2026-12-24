"
I am an attribute that a value does not have. Most accesses of a template answer an undefined value instead.
"
Class {
	#name : 'JinjaAttributeError',
	#superclass : 'JinjaPythonError',
	#category : 'Jinja-Errors',
	#package : 'Jinja',
	#tag : 'Errors'
}

{ #category : 'accessing' }
JinjaAttributeError class >> pythonName [

	^ 'AttributeError'
]
