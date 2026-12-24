"
I am a template that no loader knows. `name` answers which one.
"
Class {
	#name : 'JinjaTemplateNotFound',
	#superclass : 'JinjaError',
	#instVars : [
		'name'
	],
	#category : 'Jinja-Errors',
	#package : 'Jinja',
	#tag : 'Errors'
}

{ #category : 'accessing' }
JinjaTemplateNotFound class >> pythonName [

	^ 'TemplateNotFound'
]

{ #category : 'signaling' }
JinjaTemplateNotFound class >> signalName: aString [

	^ self new
		  name: aString;
		  signal: aString
]

{ #category : 'accessing' }
JinjaTemplateNotFound >> name [
	"Answer the name of the template that does not exist."

	^ name
]

{ #category : 'accessing' }
JinjaTemplateNotFound >> name: aString [

	name := aString
]
