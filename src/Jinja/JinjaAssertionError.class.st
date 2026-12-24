"
I am a template that can be read but makes no sense, such as one that uses a filter that does not exist or defines a block twice.
"
Class {
	#name : 'JinjaAssertionError',
	#superclass : 'JinjaSyntaxError',
	#category : 'Jinja-Errors',
	#package : 'Jinja',
	#tag : 'Errors'
}

{ #category : 'accessing' }
JinjaAssertionError class >> pythonName [

	^ 'TemplateAssertionError'
]
