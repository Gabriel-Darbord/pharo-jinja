"
I am what `namespace()` answers: an object whose attributes a template can set, also from inside a loop, where a plain variable would be forgotten.

```smalltalk
(JinjaTemplate fromString: '{% set total = namespace(price=0) %}{% for i in [2, 3] %}{% set total.price = total.price + i %}{% endfor %}{{ total.price }}') render.
	""'5'""
```
"
Class {
	#name : 'JinjaNamespace',
	#superclass : 'JinjaObject',
	#instVars : [
		'attributes'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'accessing' }
JinjaNamespace >> at: aString put: aValue [

	^ attributes at: aString put: aValue
]

{ #category : 'template' }
JinjaNamespace >> attribute: aString in: aRun [

	^ attributes at: aString ifAbsent: [ JinjaMissing ]
]

{ #category : 'accessing' }
JinjaNamespace >> attributes [

	^ attributes
]

{ #category : 'initialization' }
JinjaNamespace >> initialize [

	super initialize.
	attributes := JinjaDict new
]

{ #category : 'testing' }
JinjaNamespace >> isJinjaNamespace [

	^ true
]

{ #category : 'template' }
JinjaNamespace >> printTemplateOn: aStream in: aRun [

	aStream nextPutAll: '<Namespace '.
	aRun print: attributes on: aStream.
	aStream nextPut: $>
]

{ #category : 'accessing' }
JinjaNamespace >> pythonModule [

	^ 'jinja2.utils.'
]

{ #category : 'accessing' }
JinjaNamespace >> pythonName [

	^ 'Namespace'
]
