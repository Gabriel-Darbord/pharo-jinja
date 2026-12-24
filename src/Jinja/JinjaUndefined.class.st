"
I stand in a template for a name, an attribute or an element that does not exist. I am printed as nothing, I am false, and I have no elements. Everything else that a template does with me is a JinjaUndefinedError.

My subclasses are stricter or milder. `JinjaEnvironment>>undefinedClass:` chooses one of us.

```smalltalk
(JinjaTemplate fromString: 'Hello {{ user }}!') render. ""'Hello !'""
[ (JinjaTemplate fromString: 'Hello {{ user.name }}!') render ]
	on: JinjaUndefinedError
	do: [ :error | error messageText ]. ""'''user'' is undefined'""
```
"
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

{ #category : 'comparing' }
JinjaUndefined >> asKey [
	"Answer what stands for me as a key of a dictionary."

	^ self class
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
JinjaUndefined >> isSafe [

	^ false
]

{ #category : 'testing' }
JinjaUndefined >> isTrueIn: aRun [

	^ false
]

{ #category : 'accessing' }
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

{ #category : 'accessing' }
JinjaUndefined >> typeName [
	"Answer the name of my class in Python, for the text of an error."

	^ 'Undefined'
]
