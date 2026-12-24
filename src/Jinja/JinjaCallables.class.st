"
I am what JinjaFilters, JinjaTests and JinjaGlobals have in common: one instance serves one rendering, and knows its JinjaRun and its context.

A subclass adds a filter, a test or a function with a method and a pragma:

- `<jinjaFilter: 'default' arguments: #( value (default_value '') (boolean false) )>`
- `<jinjaTest: 'divisibleby' arguments: #( value num )>`
- `<jinjaGlobal: 'lipsum' arguments: #( (n 5) (html true) )>`

An argument with a value beside it is optional. JinjaSignature reads them. A filter or a test with the pragma `<jinjaChanges>` can give something else each time, and is never computed before the rendering.
"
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

	aValue jinjaType keyOf: aValue.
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
