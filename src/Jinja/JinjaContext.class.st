"
I hold the names that a template can read while it is rendered. `parent` has the globals of the environment and the data of the caller, and `variables` what the template sets at its top.

`blocks` has for each name the blocks of the template and of those that it extends, the first one being the one to show. `exportedNames` are the variables that a template sees when it imports this one.

A filter or a function that wants more than its arguments gets me:

```smalltalk
| environment |
environment := JinjaEnvironment new.
environment globalAt: 'whoami' put: (JinjaFunction withContext: [ :context | context at: 'user' ]).
(environment templateFromString: '{{ whoami() }}') render: { 'user' -> 'ada' } asDictionary
	""'ada'""
```
"
Class {
	#name : 'JinjaContext',
	#superclass : 'Object',
	#instVars : [
		'run',
		'name',
		'parent',
		'variables',
		'blocks',
		'exportedNames',
		'escaping',
		'filters',
		'tests',
		'globals'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JinjaContext class >> in: aRun name: aStringOrNil parent: aDictionary escaping: aJinjaEscaping [

	^ self new
		  setRun: aRun
		  name: aStringOrNil
		  parent: aDictionary
		  escaping: aJinjaEscaping
]

{ #category : 'blocks' }
JinjaContext >> addBlocksOf: aTemplate [
	"The template is extended by the ones before."

	aTemplate blocks associationsDo: [ :each | (blocks at: each key ifAbsentPut: [ OrderedCollection new ]) addLast: each value ]
]

{ #category : 'accessing' }
JinjaContext >> allVariables [

	| all |
	variables ifEmpty: [ ^ parent ].
	all := parent copy.
	all addAll: variables.
	^ all
]

{ #category : 'accessing' }
JinjaContext >> at: aString [
	"Answer the value, or an undefined one."

	| value |
	value := self valueNamed: aString.
	^ value == JinjaMissing
		  ifTrue: [ run undefinedNamed: aString ]
		  ifFalse: [ value ]
]

{ #category : 'blocks' }
JinjaContext >> blockAt: anInteger of: aString [

	| routines |
	routines := blocks at: aString.
	^ anInteger > routines size
		  ifTrue: [
				  run environment undefinedClass
					  hint: ('there is no parent block called {1}.' format: { (JinjaText quote: aString) })
					  object: JinjaMissing
					  name: 'super' ]
		  ifFalse: [ JinjaBlockReference to: aString at: anInteger in: self ]
]

{ #category : 'accessing' }
JinjaContext >> blocks [

	^ blocks
]

{ #category : 'copying' }
JinjaContext >> derivedWith: locals [
	"Answer a context for a part that also sees these variables."

	| derived |
	derived := self class
		           in: run
		           name: name
		           parent: (self allVariables copy
				            addAll: locals;
				            yourself)
		           escaping: escaping.
	derived blocks addAll: blocks.
	^ derived
]

{ #category : 'accessing' }
JinjaContext >> environment [

	^ run environment
]

{ #category : 'accessing' }
JinjaContext >> escaping [

	^ escaping
]

{ #category : 'accessing' }
JinjaContext >> escaping: anObject [

	escaping := anObject
]

{ #category : 'accessing' }
JinjaContext >> exported [

	| exported |
	exported := JinjaNameDictionary new.
	exportedNames do: [ :each | exported at: each put: (variables at: each) ].
	^ exported
]

{ #category : 'accessing' }
JinjaContext >> exportedNames [

	^ exportedNames
]

{ #category : 'accessing' }
JinjaContext >> filterNamed: aString [

	^ self functionNamed: aString of: #filters
]

{ #category : 'accessing' }
JinjaContext >> filters [
	"Answer the filters that work in this context."

	^ filters ifNil: [ filters := JinjaFilters in: self ]
]

{ #category : 'accessing' }
JinjaContext >> functionNamed: aString of: aKind [
	"Answer a filter or a test for a filter such as `map`, which gets the name as an argument."

	^ (self environment functionNamed: aString of: aKind) ifNil: [
			  JinjaRuntimeError signal: ('No {1} named {2}.' format: {
						   (aKind allButLast: 1).
						   (JinjaText quote: aString) }) ]
]

{ #category : 'accessing' }
JinjaContext >> globals [
	"Answer the built-in functions that work in this context."

	^ globals ifNil: [ globals := JinjaGlobals in: self ]
]

{ #category : 'accessing' }
JinjaContext >> name [

	^ name
]

{ #category : 'accessing' }
JinjaContext >> parent [

	^ parent
]

{ #category : 'printing' }
JinjaContext >> printOn: aStream [

	super printOn: aStream.
	name ifNotNil: [
			aStream
				nextPutAll: ' of ';
				nextPutAll: name ]
]

{ #category : 'accessing' }
JinjaContext >> run [

	^ run
]

{ #category : 'accessing' }
JinjaContext >> setImported: aString to: aValue [
	"The template imports something, which it does not export again."

	variables at: aString put: aValue.
	exportedNames remove: aString ifAbsent: [ ]
]

{ #category : 'initialization' }
JinjaContext >> setRun: aRun name: aStringOrNil parent: aDictionary escaping: aJinjaEscaping [

	run := aRun.
	name := aStringOrNil.
	parent := aDictionary.
	escaping := aJinjaEscaping.
	variables := JinjaNameDictionary new.
	blocks := JinjaNameDictionary new.
	exportedNames := JinjaNameSet new
]

{ #category : 'accessing' }
JinjaContext >> setVariable: aString to: aValue [
	"The template sets a variable at its top."

	variables at: aString put: aValue.
	(aString beginsWith: '_') ifFalse: [ exportedNames add: aString ]
]

{ #category : 'blocks' }
JinjaContext >> superOf: aRoutine [
	"Answer the block that the one of the routine replaces."

	| routines |
	routines := blocks at: aRoutine name.
	^ self blockAt: (routines indexOf: aRoutine) + 1 of: aRoutine name
]

{ #category : 'accessing' }
JinjaContext >> tests [

	^ tests ifNil: [ tests := JinjaTests in: self ]
]

{ #category : 'accessing' }
JinjaContext >> valueNamed: aString [
	"Answer the value, or JinjaMissing."

	^ (variables at: aString ifAbsent: [ parent at: aString ifAbsent: [ ^ JinjaMissing ] ]) asJinjaValue
]

{ #category : 'accessing' }
JinjaContext >> variables [

	^ variables
]
