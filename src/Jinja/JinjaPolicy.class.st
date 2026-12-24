"
I know which messages a template may send to the objects of the program. At first there are none.

A message without arguments is an attribute for the template. One with arguments is a method, whose name is the selector with `_` between its parts: `#from:to:` is `from_to`. What is allowed for a class is allowed for its subclasses.

```smalltalk
| environment |
environment := JinjaEnvironment new.
environment policy allow: #( #name ) of: Class.
(environment templateFromString: '{{ thing.name }}') render: { 'thing' -> Object } asDictionary
	""'Object'""
```
"
Class {
	#name : 'JinjaPolicy',
	#superclass : 'Object',
	#instVars : [
		'messages'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'accessing' }
JinjaPolicy >> allow: selectors of: aClass [
	"A template may send the messages to the instances of the class and of its subclasses."

	| allowed |
	allowed := messages at: aClass ifAbsentPut: [ Dictionary new ].
	selectors do: [ :each | allowed at: (self nameOf: each) put: each asSymbol ]
]

{ #category : 'accessing' }
JinjaPolicy >> attribute: aString of: anObject [
	"Answer the value of a message without arguments, a method for one with arguments, or JinjaMissing."

	| selector |
	selector := self selectorNamed: aString for: anObject.
	selector ifNil: [
			self checkAttribute: aString of: anObject.
			^ JinjaMissing ].
	^ selector isUnary
		  ifTrue: [ (anObject perform: selector) asJinjaValue ]
		  ifFalse: [ JinjaForeignMethod receiver: anObject selector: selector ]
]

{ #category : 'accessing' }
JinjaPolicy >> checkAttribute: aString of: anObject [
	"Say so when the object understands the message, because the program has to allow it."

	{
		aString.
		(aString , ':').
		((aString copyReplaceAll: '_' with: ':') , ':') } do: [ :each |
			(Symbol findInterned: each) ifNotNil: [ :selector |
					(anObject class canUnderstand: selector) ifTrue: [
							JinjaSecurityError signal:
								('the template may not send #{1} to an instance of {2}: allow it in the policy of the environment' format: {
										 selector.
										 anObject class name }) ] ] ]
]

{ #category : 'initialization' }
JinjaPolicy >> initialize [

	super initialize.
	messages := Dictionary new
]

{ #category : 'accessing' }
JinjaPolicy >> nameOf: aSelector [
	"Answer how a template writes the selector: `from_to` for `#from:to:`."

	^ (aSelector copyReplaceAll: ':' with: '_') trimRight: [ :each | each = $_ ]
]

{ #category : 'copying' }
JinjaPolicy >> postCopy [

	super postCopy.
	messages := messages collect: [ :each | each copy ]
]

{ #category : 'accessing' }
JinjaPolicy >> selectorNamed: aString for: anObject [
	"Answer the selector that a template may send, or nil."

	messages ifEmpty: [ ^ nil ].
	anObject class withAllSuperclassesDo: [ :each |
		messages at: each ifPresent: [ :allowed | allowed at: aString ifPresent: [ :selector | ^ selector ] ] ].
	^ nil
]
