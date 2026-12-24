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

	(self isAddedTo: anotherValue in: aRun) ifFalse: [ ^ JinjaMissing ].
	^ JinjaMarkup on: (aRun join: {
				   aValue string.
				   (aRun escapedTextOf: anotherValue) })
]

{ #category : 'values' }
JinjaMarkupType >> argument: aValue orFail: aString in: aRun [
	"Answer the text, escaped when it is not safe."

	^ aRun escapedTextOf: aValue
]

{ #category : 'accessing' }
JinjaMarkupType >> describe: aValue [

	^ 'markupsafe.Markup object'
]

{ #category : 'methods - html' }
JinjaMarkupType >> escape: aValue with: anotherValue in: aRun [

	<jinjaMethod: 'escape' arguments: #( s #/ )>
	^ aRun escape: anotherValue
]

{ #category : 'values' }
JinjaMarkupType >> escapedTextOf: aValue in: aRun [

	^ aValue string
]

{ #category : 'testing' }
JinjaMarkupType >> isAddedTo: aValue in: aRun [
	"Answer whether Python joins me and the value: it does so for each value with the method `__html__`, which an undefined one can have."

	^ aValue jinjaType isText or: [ aRun isSafe: aValue ]
]

{ #category : 'testing' }
JinjaMarkupType >> isInherited: aString [
	"Answer whether Markup of Python takes the method from str as it is."

	^ (aString beginsWith: 'is') or: [ #( 'count' 'endswith' 'find' 'index' 'rfind' 'rindex' 'startswith' ) includes: aString ]
]

{ #category : 'testing' }
JinjaMarkupType >> isMarkup [

	^ true
]

{ #category : 'operators' }
JinjaMarkupType >> multiply: aValue with: anotherValue in: aRun [
	"Refuse the value here, before an undefined one says that it is undefined."

	anotherValue jinjaType isIntegral ifFalse: [ JinjaTypeError signal: (self refusalToMultiplyWith: anotherValue) ].
	^ super multiply: aValue with: anotherValue in: aRun
]

{ #category : 'accessing' }
JinjaMarkupType >> name [

	^ 'Markup'
]

{ #category : 'methods - changing' }
JinjaMarkupType >> part: aValue at: anIndex in: aRun [

	^ aRun escapedTextOf: aValue
]

{ #category : 'values' }
JinjaMarkupType >> print: aValue on: aStream in: aRun [

	aStream nextPutAll: 'Markup('.
	super print: aValue on: aStream in: aRun.
	aStream nextPut: $)
]

{ #category : 'printing' }
JinjaMarkupType >> printMethod: aMember of: aValue on: aStream in: aRun [

	(self isInherited: aMember name)
		ifTrue: [
				super
					printMethod: aMember
					of: aValue
					on: aStream
					in: aRun ]
		ifFalse: [
				self
					printPythonMethod: aMember
					of: aValue
					on: aStream
					in: aRun ]
]

{ #category : 'operators' }
JinjaMarkupType >> reflectedAdd: aValue with: anotherValue in: aRun [

	(self isAddedTo: anotherValue in: aRun) ifFalse: [ ^ JinjaMissing ].
	^ JinjaMarkup on: (aRun join: {
				   (aRun escapedTextOf: anotherValue).
				   aValue string })
]

{ #category : 'errors' }
JinjaMarkupType >> refusalToAdd: aValue [

	^ nil
]

{ #category : 'errors' }
JinjaMarkupType >> refusalToMultiplyWith: aValue [

	^ '{1} object cannot be interpreted as an integer' format: { (JinjaText quote: (aValue jinjaType nameOf: aValue)) }
]

{ #category : 'values' }
JinjaMarkupType >> result: aString [

	^ JinjaMarkup on: aString
]

{ #category : 'values' }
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
