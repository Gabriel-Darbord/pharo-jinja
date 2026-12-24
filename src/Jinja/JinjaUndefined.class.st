Class {
	#name : 'JinjaUndefined',
	#superclass : 'Object',
	#instVars : [
		'hint',
		'object',
		'name',
		'errorClass'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaUndefined class >> hint: aString [

	^ self hint: aString object: JinjaMissing name: nil
]

{ #category : 'instance creation' }
JinjaUndefined class >> hint: aStringOrNil object: anObject name: aValue [

	^ self
		  hint: aStringOrNil
		  object: anObject
		  name: aValue
		  errorClass: JinjaUndefinedError
]

{ #category : 'instance creation' }
JinjaUndefined class >> hint: aStringOrNil object: anObject name: aValue errorClass: anErrorClass [

	^ self new
		  setHint: aStringOrNil
		  object: anObject
		  name: aValue
		  errorClass: anErrorClass
]

{ #category : 'instance creation' }
JinjaUndefined class >> named: aString [
	"A name that nothing has."

	^ self hint: nil object: JinjaMissing name: aString
]

{ #category : 'accessing' }
JinjaUndefined >> attribute: aValue in: aRun [
	"Answer an attribute or an element of me."

	self failIn: aRun
]

{ #category : 'accessing' }
JinjaUndefined >> elementsIn: aRun [

	^ #(  )
]

{ #category : 'comparing' }
JinjaUndefined >> equals: aValue in: aRun [

	^ self class == aValue class
]

{ #category : 'accessing' }
JinjaUndefined >> errorClass [

	^ errorClass
]

{ #category : 'errors' }
JinjaUndefined >> failIn: aRun [

	errorClass signal: (self messageIn: aRun)
]

{ #category : 'accessing' }
JinjaUndefined >> hint [

	^ hint
]

{ #category : 'testing' }
JinjaUndefined >> isTrueIn: aRun [

	^ false
]

{ #category : 'converting' }
JinjaUndefined >> jinjaType [

	^ JinjaUndefinedType instance
]

{ #category : 'errors' }
JinjaUndefined >> messageIn: aRun [
	"Answer what is wrong, in the words of Jinja."

	| owner text |
	hint ifNotNil: [ ^ hint ].
	text := aRun printOf: name.
	object == JinjaMissing ifTrue: [ ^ text , ' is undefined' ].
	owner := object jinjaType describe: object.
	^ name jinjaType isText
		  ifTrue: [
				  '{1} has no attribute {2}' format: {
						  (JinjaText quote: owner).
						  text } ]
		  ifFalse: [
				  '{1} has no element {2}' format: {
						  owner.
						  text } ]
]

{ #category : 'accessing' }
JinjaUndefined >> name [

	^ name
]

{ #category : 'accessing' }
JinjaUndefined >> object [

	^ object
]

{ #category : 'initialization' }
JinjaUndefined >> setHint: aStringOrNil object: anObject name: aValue errorClass: anErrorClass [

	hint := aStringOrNil.
	object := anObject.
	name := aValue.
	errorClass := anErrorClass
]

{ #category : 'printing' }
JinjaUndefined >> textIn: aRun [

	^ ''
]
