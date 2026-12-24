"
An argument of a filter breaks a condition that Jinja checks with `assert`.
"
Class {
	#name : 'JinjaFailedAssertionError',
	#superclass : 'JinjaPythonError',
	#category : 'Jinja-Errors',
	#package : 'Jinja',
	#tag : 'Errors'
}

{ #category : 'accessing' }
JinjaFailedAssertionError class >> pythonName [

	^ 'AssertionError'
]
