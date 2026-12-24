"
I am an operation on a value of the right type that is not possible, such as `'x'.index('y')`.
"
Class {
	#name : 'JinjaValueError',
	#superclass : 'JinjaPythonError',
	#category : 'Jinja-Errors',
	#package : 'Jinja',
	#tag : 'Errors'
}

{ #category : 'accessing' }
JinjaValueError class >> pythonName [

	^ 'ValueError'
]
