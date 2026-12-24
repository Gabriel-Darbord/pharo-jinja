"
I am an index outside of a list. Most accesses of a template answer an undefined value instead.
"
Class {
	#name : 'JinjaIndexError',
	#superclass : 'JinjaPythonError',
	#category : 'Jinja-Errors',
	#package : 'Jinja',
	#tag : 'Errors'
}

{ #category : 'accessing' }
JinjaIndexError class >> pythonName [

	^ 'IndexError'
]
