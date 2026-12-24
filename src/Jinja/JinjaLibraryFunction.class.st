"
I am a filter, a test or a function of a program, written as a method of a subclass of `JinjaCallables`. The pragma of the method gives its name and the names of its arguments, as for those of Jinja, so a template can give the arguments by name.

`JinjaEnvironment>>addFunctionsOf:` makes me. For a small function without named arguments, a block is enough: see `JinjaEnvironment>>filterAt:put:`.
"
Class {
	#name : 'JinjaLibraryFunction',
	#superclass : 'JinjaBuiltin',
	#instVars : [
		'library'
	],
	#category : 'Jinja-Extensions',
	#package : 'Jinja',
	#tag : 'Extensions'
}

{ #category : 'instance creation' }
JinjaLibraryFunction class >> from: aPragma [

	^ (super from: aPragma) ifNotNil: [ :function | function library: aPragma methodClass ]
]

{ #category : 'template' }
JinjaLibraryFunction >> call: arguments keywords: keywords in: aFrame [

	aFrame run tick.
	^ ((library in: aFrame context) perform: selector withArguments: (self bind: arguments keywords: keywords)) asJinjaValue
]

{ #category : 'testing' }
JinjaLibraryFunction >> canFold [
	"A function of the program may answer something else each time."

	^ false
]

{ #category : 'testing' }
JinjaLibraryFunction >> isBuiltin [

	^ false
]

{ #category : 'accessing' }
JinjaLibraryFunction >> library: aCallablesClass [

	library := aCallablesClass
]
