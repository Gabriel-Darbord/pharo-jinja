"
I am the variable `self` of a template: `self.title()` writes the block `title` once more.
"
Class {
	#name : 'JinjaTemplateReference',
	#superclass : 'JinjaObject',
	#instVars : [
		'context'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JinjaTemplateReference class >> on: aContext [

	^ self new setContext: aContext
]

{ #category : 'template' }
JinjaTemplateReference >> attribute: aString in: aRun [

	^ (context blocks includesKey: aString)
		  ifTrue: [ context blockAt: 1 of: aString ]
		  ifFalse: [ JinjaMissing ]
]

{ #category : 'testing' }
JinjaTemplateReference >> isIndexed [

	^ true
]

{ #category : 'template' }
JinjaTemplateReference >> itemAt: aValue in: aRun [

	^ aValue jinjaType isText
		  ifTrue: [ self attribute: (aRun textOf: aValue) in: aRun ]
		  ifFalse: [ JinjaMissing ]
]

{ #category : 'template' }
JinjaTemplateReference >> printTemplateOn: aStream in: aRun [

	aStream
		nextPutAll: '<TemplateReference ';
		nextPutAll: (aRun printOf: context name);
		nextPut: $>
]

{ #category : 'accessing' }
JinjaTemplateReference >> pythonModule [

	^ 'jinja2.runtime.'
]

{ #category : 'accessing' }
JinjaTemplateReference >> pythonName [

	^ 'TemplateReference'
]

{ #category : 'initialization' }
JinjaTemplateReference >> setContext: aContext [

	context := aContext
]
