Class {
	#name : 'JinjaCallables',
	#superclass : 'Object',
	#instVars : [
		'context',
		'run'
	],
	#category : 'Jinja-Filters',
	#package : 'Jinja',
	#tag : 'Filters'
}

{ #category : 'instance creation' }
JinjaCallables class >> in: aContext [

	^ self new setContext: aContext
]

{ #category : 'private' }
JinjaCallables >> failAttribute: aString of: aValue [
	"The filter needs a method that the value does not have."

	| type |
	type := aValue jinjaType.
	type isUndefined ifTrue: [ aValue failIn: run ].
	JinjaAttributeError signal: ('{1} object has no attribute {2}' format: {
				 (JinjaText quote: (type nameOf: aValue)).
				 (JinjaText quote: aString) })
]

{ #category : 'private' }
JinjaCallables >> frame [
	"Answer a frame for a call of another function."

	^ (JinjaFrame new: 0)
		  run: run;
		  context: context;
		  yourself
]

{ #category : 'private' }
JinjaCallables >> functionFor: aValue of: aKind [
	"Answer the filter or the test that a template gives by its name."

	^ context
		  functionNamed: (aValue jinjaType isText
				   ifTrue: [ run textOf: aValue ]
				   ifFalse: [ run printOf: aValue ])
		  of: aKind
]

{ #category : 'private' }
JinjaCallables >> isEscaping [

	^ context escaping isActive
]

{ #category : 'initialization' }
JinjaCallables >> setContext: aContext [

	context := aContext.
	run := aContext run
]

{ #category : 'private' }
JinjaCallables >> undefinedWithHint: aString [

	^ context environment undefinedClass hint: aString
]
