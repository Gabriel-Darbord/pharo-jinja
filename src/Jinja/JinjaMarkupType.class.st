"
I am `Markup` of the Python package markupsafe: a string that is safe in HTML. What is added to it is escaped first, and the result is safe again.
"
Class {
	#name : 'JinjaMarkupType',
	#superclass : 'JinjaStringType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'operators' }
JinjaMarkupType >> add: aValue with: anotherValue in: aRun [

	anotherValue jinjaType isText ifFalse: [ ^ JinjaMissing ].
	^ JinjaMarkup on: (aRun join: {
				   aValue string.
				   (aRun escapedTextOf: anotherValue) })
]

{ #category : 'converting' }
JinjaMarkupType >> argument: aValue in: aRun [
	"Answer the text, escaped when it is not safe."

	aValue jinjaType isText ifFalse: [ ^ super argument: aValue in: aRun ].
	^ aRun escapedTextOf: aValue
]

{ #category : 'methods - html' }
JinjaMarkupType >> escape: aValue with: anotherValue in: aRun [

	<jinjaMethod: 'escape' arguments: #( s #/ )>
	^ aRun escape: anotherValue
]

{ #category : 'converting' }
JinjaMarkupType >> escapedTextOf: aValue in: aRun [

	^ aValue string
]

{ #category : 'testing' }
JinjaMarkupType >> isMarkup [

	^ true
]

{ #category : 'accessing' }
JinjaMarkupType >> name [

	^ 'Markup'
]

{ #category : 'methods - changing' }
JinjaMarkupType >> part: aValue at: anIndex in: aRun [

	^ aRun escapedTextOf: aValue
]

{ #category : 'converting' }
JinjaMarkupType >> print: aValue on: aStream in: aRun [

	aStream nextPutAll: 'Markup('.
	super print: aValue on: aStream in: aRun.
	aStream nextPut: $)
]

{ #category : 'operators' }
JinjaMarkupType >> reflectedAdd: aValue with: anotherValue in: aRun [

	anotherValue jinjaType isText ifFalse: [ ^ JinjaMissing ].
	^ JinjaMarkup on: (aRun join: {
				   (aRun escapedTextOf: anotherValue).
				   aValue string })
]

{ #category : 'converting' }
JinjaMarkupType >> result: aString [

	^ JinjaMarkup on: aString
]

{ #category : 'converting' }
JinjaMarkupType >> stringOf: aValue [

	^ aValue string
]

{ #category : 'methods - html' }
JinjaMarkupType >> stripTags: aValue in: aRun [

	<jinjaMethod: 'striptags' arguments: #(  )>
	^ JinjaText stripTags: aValue string in: aRun
]

{ #category : 'methods - html' }
JinjaMarkupType >> unescape: aValue in: aRun [

	<jinjaMethod: 'unescape' arguments: #(  )>
	^ JinjaEntities unescape: aValue string
]
