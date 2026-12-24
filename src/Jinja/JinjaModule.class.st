Class {
	#name : 'JinjaModule',
	#superclass : 'JinjaObject',
	#instVars : [
		'template',
		'context',
		'text'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JinjaModule class >> of: aTemplate context: aContext text: aString [

	^ self new setTemplate: aTemplate context: aContext text: aString
]

{ #category : 'accessing' }
JinjaModule >> at: aString [

	^ self at: aString ifAbsent: [ JinjaKeyError signal: (JinjaText quote: aString) ]
]

{ #category : 'accessing' }
JinjaModule >> at: aString ifAbsent: aBlock [

	^ (context exportedNames includes: aString)
		  ifTrue: [ context valueNamed: aString ]
		  ifFalse: aBlock
]

{ #category : 'accessing' }
JinjaModule >> attribute: aString in: aRun [

	^ self at: aString ifAbsent: [ super attribute: aString in: aRun ]
]

{ #category : 'calling' }
JinjaModule >> call: aString with: arguments [
	"Answer the text of a macro of the template. The arguments are values."

	| run |
	run := context run.
	run reset.
	^ run locateErrorsIn: [ run call: (self at: aString) with: (arguments collect: [ :each | each asJinjaValue ]) ]
]

{ #category : 'printing' }
JinjaModule >> escapedTextIn: aRun [
	"What a template has written is safe."

	^ text
]

{ #category : 'testing' }
JinjaModule >> isSafe [

	^ true
]

{ #category : 'accessing' }
JinjaModule >> name [

	^ template name
]

{ #category : 'accessing' }
JinjaModule >> names [
	"Answer the names of what the template exports."

	^ context exportedNames asArray sort
]

{ #category : 'printing' }
JinjaModule >> printTemplateOn: aStream in: aRun [

	aStream nextPutAll: '<TemplateModule '.
	self name ifNil: [ aStream nextPutAll: 'without a name' ] ifNotNil: [ :name | JinjaText quote: name on: aStream ].
	aStream nextPut: $>
]

{ #category : 'accessing' }
JinjaModule >> pythonName [

	^ 'TemplateModule'
]

{ #category : 'initialization' }
JinjaModule >> setTemplate: aTemplate context: aContext text: aString [

	template := aTemplate.
	context := aContext.
	text := aString
]

{ #category : 'accessing' }
JinjaModule >> text [
	"Answer what the template writes itself."

	^ text
]

{ #category : 'printing' }
JinjaModule >> textIn: aRun [

	^ text
]
