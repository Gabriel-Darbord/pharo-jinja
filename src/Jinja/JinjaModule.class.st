"
I am a template after its rendering, with the macros and variables that it has made at its top. `{% import %}` gives me to a template, and `JinjaTemplate>>module` to a program.

```smalltalk
| module |
module := (JinjaTemplate fromString: '{% macro bold(text) %}<b>{{ text }}</b>{% endmacro %}{% set version = 2 %}') module.
module call: 'bold' with: #( '1 < 2' ). ""JinjaMarkup('<b>1 &lt; 2</b>')""
module at: 'version'. ""2""
```
"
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
		  ifFalse: [ aBlock value ]
]

{ #category : 'template' }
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

{ #category : 'template' }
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

{ #category : 'template' }
JinjaModule >> printTemplateOn: aStream in: aRun [

	aStream nextPutAll: '<TemplateModule '.
	self name ifNil: [ aStream nextPutAll: 'without a name' ] ifNotNil: [ :name | JinjaText quote: name on: aStream ].
	aStream nextPut: $>
]

{ #category : 'accessing' }
JinjaModule >> pythonModule [

	^ 'jinja2.environment.'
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

{ #category : 'template' }
JinjaModule >> textIn: aRun [

	^ text
]
