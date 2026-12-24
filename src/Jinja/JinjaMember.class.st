"
I am a method or an attribute that a template can use on a value of Python or on a `JinjaObject`. I come from a pragma:

- `&lt;jinjaAttribute: 'index'&gt;` is read as `loop.index`.
- `&lt;jinjaMethod: 'split' arguments: #( (sep nil) (maxsplit -1) )&gt;` is called as `text.split(',')`.
- `&lt;jinjaMutator: 'append' arguments: #( object )&gt;` is the same, for a method that changes its receiver.

The method below the pragma gets the arguments in the order of the pragma.
"
Class {
	#name : 'JinjaMember',
	#superclass : 'Object',
	#instVars : [
		'name',
		'selector',
		'signature',
		'isAttribute',
		'isMutator'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaMember class >> allIn: aClass [
	"Answer a dictionary with the members that the class and its superclasses declare, by name."

	| found |
	found := Dictionary new.
	aClass withAllSuperclasses reverseDo: [ :each |
			each methods do: [ :method |
				method pragmas do: [ :pragma | (self from: pragma) ifNotNil: [ :member | found at: member name put: member ] ] ] ].
	^ found
]

{ #category : 'instance creation' }
JinjaMember class >> from: aPragma [
	"Answer the member, or nil when the pragma is about something else."

	aPragma selector == #jinjaAttribute: ifTrue: [
			^ self new
				  setName: aPragma arguments first
				  selector: aPragma methodSelector
				  signature: nil
				  isMutator: false ].
	(#( #jinjaMethod:arguments: #jinjaMutator:arguments: ) includes: aPragma selector) ifFalse: [ ^ nil ].
	^ self new
		  setName: aPragma arguments first
		  selector: aPragma methodSelector
		  signature: (JinjaSignature from: aPragma arguments second)
		  isMutator: aPragma selector == #jinjaMutator:arguments:
]

{ #category : 'accessing' }
JinjaMember >> isAttribute [

	^ isAttribute
]

{ #category : 'accessing' }
JinjaMember >> isMutator [

	^ isMutator
]

{ #category : 'accessing' }
JinjaMember >> name [

	^ name
]

{ #category : 'accessing' }
JinjaMember >> selector [

	^ selector
]

{ #category : 'initialization' }
JinjaMember >> setName: aString selector: aSelector signature: aSignatureOrNil isMutator: aBoolean [

	name := aString.
	selector := aSelector.
	signature := aSignatureOrNil.
	isAttribute := aSignatureOrNil isNil.
	isMutator := aBoolean
]

{ #category : 'accessing' }
JinjaMember >> signature [

	^ signature
]
