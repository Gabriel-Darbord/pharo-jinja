"
I am a list of templates of which none exists. `names` answers them.
"
Class {
	#name : 'JinjaTemplatesNotFound',
	#superclass : 'JinjaTemplateNotFound',
	#instVars : [
		'names'
	],
	#category : 'Jinja-Errors',
	#package : 'Jinja',
	#tag : 'Errors'
}

{ #category : 'accessing' }
JinjaTemplatesNotFound class >> pythonName [

	^ 'TemplatesNotFound'
]

{ #category : 'accessing' }
JinjaTemplatesNotFound >> names [

	^ names
]

{ #category : 'accessing' }
JinjaTemplatesNotFound >> names: aCollection [

	names := aCollection.
	aCollection ifNotEmpty: [ self name: aCollection last ]
]
