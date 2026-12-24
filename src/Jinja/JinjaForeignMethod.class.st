"
I am a message with arguments that a template may send to an object of the program: `person.greet` before the parentheses.
"
Class {
	#name : 'JinjaForeignMethod',
	#superclass : 'JinjaObject',
	#instVars : [
		'receiver',
		'selector'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaForeignMethod class >> receiver: anObject selector: aSelector [

	^ self new setReceiver: anObject selector: aSelector
]

{ #category : 'template' }
JinjaForeignMethod >> call: arguments keywords: keywords in: aFrame [

	(keywords isEmpty and: [ arguments size = selector numArgs ]) ifFalse: [
			JinjaTypeError signal: ('#{1} needs {2} arguments without names' format: {
						 selector.
						 selector numArgs }) ].
	^ (receiver perform: selector withArguments: arguments) asJinjaValue
]

{ #category : 'testing' }
JinjaForeignMethod >> isCallable [

	^ true
]

{ #category : 'accessing' }
JinjaForeignMethod >> pythonName [

	^ 'method'
]

{ #category : 'initialization' }
JinjaForeignMethod >> setReceiver: anObject selector: aSelector [

	receiver := anObject.
	selector := aSelector
]
