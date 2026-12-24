"
I am what `super` and `self.title` are in a template: a block that can be called. The index says which of the templates around it is mine, the first one being the one that was rendered.
"
Class {
	#name : 'JinjaBlockReference',
	#superclass : 'JinjaObject',
	#instVars : [
		'name',
		'index',
		'context'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JinjaBlockReference class >> to: aString at: anInteger in: aContext [

	^ self new setName: aString index: anInteger context: aContext
]

{ #category : 'template' }
JinjaBlockReference >> call: arguments keywords: keywords in: aFrame [

	| run text |
	(arguments isEmpty and: [ keywords isEmpty ]) ifFalse: [ JinjaTypeError signal: 'a block takes no arguments' ].
	run := aFrame run.
	text := run capture: [ run perform: ((context blocks at: name) at: index) context: context outer: nil ].
	^ context escaping isActive
		  ifTrue: [ JinjaMarkup on: text ]
		  ifFalse: [ text ]
]

{ #category : 'testing' }
JinjaBlockReference >> isCallable [

	^ true
]

{ #category : 'accessing' }
JinjaBlockReference >> name [

	<jinjaAttribute: 'name'>
	^ name
]

{ #category : 'accessing' }
JinjaBlockReference >> pythonModule [

	^ 'jinja2.runtime.'
]

{ #category : 'initialization' }
JinjaBlockReference >> setName: aString index: anInteger context: aContext [

	name := aString.
	index := anInteger.
	context := aContext
]

{ #category : 'accessing' }
JinjaBlockReference >> superBlock [

	<jinjaAttribute: 'super'>
	^ context blockAt: index + 1 of: name
]
