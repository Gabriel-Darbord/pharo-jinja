"
I am an object of the program that the tests give to a template. `isDeleted` tells whether a template has sent me a message that it must not send.
"
Class {
	#name : 'JinjaTestPerson',
	#superclass : 'Object',
	#instVars : [
		'name',
		'friends',
		'isDeleted'
	],
	#category : 'Jinja-Tests-Objects',
	#package : 'Jinja-Tests',
	#tag : 'Objects'
}

{ #category : 'instance creation' }
JinjaTestPerson class >> named: aString [

	^ self new name: aString
]

{ #category : 'greeting' }
JinjaTestPerson >> _secret [

	^ 'secret'
]

{ #category : 'removing' }
JinjaTestPerson >> delete [
	"No template may do this."

	isDeleted := true
]

{ #category : 'greeting' }
JinjaTestPerson >> fail [
	"Signal an error of the program, not of the library."

	^ self error: 'the program failed'
]

{ #category : 'accessing' }
JinjaTestPerson >> friends [

	^ friends
]

{ #category : 'accessing' }
JinjaTestPerson >> friends: aCollection [

	friends := aCollection
]

{ #category : 'greeting' }
JinjaTestPerson >> from: aString to: anotherString [

	^ '{1} goes from {2} to {3}' format: {
			  name.
			  aString.
			  anotherString }
]

{ #category : 'greeting' }
JinjaTestPerson >> greet: aString [

	^ 'Hello {1}, I am {2}' format: {
			  aString.
			  name }
]

{ #category : 'initialization' }
JinjaTestPerson >> initialize [

	super initialize.
	friends := #(  ).
	isDeleted := false
]

{ #category : 'testing' }
JinjaTestPerson >> isDeleted [

	^ isDeleted
]

{ #category : 'accessing' }
JinjaTestPerson >> name [

	^ name
]

{ #category : 'accessing' }
JinjaTestPerson >> name: aString [

	name := aString
]

{ #category : 'printing' }
JinjaTestPerson >> printOn: aStream [

	aStream << 'person ' << name
]
