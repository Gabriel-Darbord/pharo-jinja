"
I am a template that is ready to be rendered, any number of times and by several processes at once. I hold no data of a rendering.

```smalltalk
| template |
template := JinjaTemplate fromString: 'Hello {{ name | title }}!{% for item in items %} {{ loop.index }}. {{ item }}{% endfor %}'.
template render: { 'name' -> 'ada'. 'items' -> #( 'tea' 'bread' ) } asDictionary
	""'Hello Ada! 1. tea 2. bread'""
```

A template that is loaded by its name comes from `JinjaEnvironment>>#templateNamed:`.
"
Class {
	#name : 'JinjaTemplate',
	#superclass : 'Object',
	#instVars : [
		'environment',
		'name',
		'source',
		'root',
		'blocks',
		'origin',
		'neededNames'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JinjaTemplate class >> from: aString name: aNameOrNil environment: anEnvironment [

	^ self new setSource: aString name: aNameOrNil environment: anEnvironment
]

{ #category : 'instance creation' }
JinjaTemplate class >> fromString: aString [
	"Answer a template with the settings of a new environment."

	^ JinjaEnvironment default templateFromString: aString
]

{ #category : 'private' }
JinjaTemplate >> bind: aString [
	"The parser knows the source as it is with its line ends made the same, which is what the lines of errors count in."

	| parser |
	parser := environment parserOn: aString name: name.
	source := parser source.
	self bindNode: (self nodeFrom: parser)
]

{ #category : 'private' }
JinjaTemplate >> bindNode: aTemplateNode [

	| binder |
	binder := JinjaBinder on: environment template: self source: source.
	binder bind: aTemplateNode.
	root := binder root.
	blocks := binder blocks.
	neededNames := binder neededNames
]

{ #category : 'accessing' }
JinjaTemplate >> blocks [
	"Answer the routines of my blocks, by name."

	^ blocks
]

{ #category : 'accessing' }
JinjaTemplate >> environment [

	^ environment
]

{ #category : 'testing' }
JinjaTemplate >> isCurrent [
	"Answer whether my source is still the same where I was loaded from."

	^ origin isNil or: [ origin isCurrent ]
]

{ #category : 'testing' }
JinjaTemplate >> isJinjaTemplate [

	^ true
]

{ #category : 'rendering' }
JinjaTemplate >> module [

	^ self module: #(  )
]

{ #category : 'rendering' }
JinjaTemplate >> module: aDictionary [
	"Answer what another template gets when it imports me: the macros and the variables that I set at the top."

	| run context |
	run := JinjaRun in: environment.
	context := self newContextIn: run data: aDictionary.
	^ JinjaModule of: self context: context text: (run render: self in: context)
]

{ #category : 'accessing' }
JinjaTemplate >> name [
	"Answer the name that I was loaded by, or nil when I was made from a string."

	^ name
]

{ #category : 'accessing' }
JinjaTemplate >> neededNames [
	"Answer the names that I read from the data or from the environment. JinjaTemplate>>#requirements tells them apart."

	^ neededNames
]

{ #category : 'private' }
JinjaTemplate >> newContextIn: aRun data: aDictionary [

	| variables |
	variables := JinjaNameDictionary newFrom: environment globals.
	aDictionary asDictionary keysAndValuesDo: [ :key :value | variables at: key asString put: value ].
	^ self newContextIn: aRun sharing: variables
]

{ #category : 'private' }
JinjaTemplate >> newContextIn: aRun sharing: aDictionary [
	"Answer a context that starts with these variables."

	^ (JinjaContext
		   in: aRun
		   name: name
		   parent: aDictionary
		   escaping: (JinjaEscaping active: (environment escapesTemplateNamed: name)))
		  addBlocksOf: self;
		  yourself
]

{ #category : 'accessing' }
JinjaTemplate >> node [
	"Answer the template as a tree of nodes. It is read again each time, because the nodes that I render have changed."

	^ self nodeFrom: (environment parserOn: source name: name)
]

{ #category : 'private' }
JinjaTemplate >> nodeFrom: aParser [

	^ aParser parse
]

{ #category : 'accessing' }
JinjaTemplate >> origin: aSource [

	origin := aSource
]

{ #category : 'printing' }
JinjaTemplate >> printOn: aStream [

	super printOn: aStream.
	name ifNotNil: [
			aStream
				nextPutAll: ' ';
				nextPutAll: name ]
]

{ #category : 'rendering' }
JinjaTemplate >> render [

	^ self render: #(  )
]

{ #category : 'rendering' }
JinjaTemplate >> render: aDictionary [
	"Answer my text. The keys are the names that I read. An array of associations does too."

	| run |
	run := JinjaRun in: environment.
	^ run render: self in: (self newContextIn: run data: aDictionary)
]

{ #category : 'accessing' }
JinjaTemplate >> requirements [
	"Answer what I need to be rendered: variables, other templates, filters, tests and functions."

	^ JinjaRequirements of: self
]

{ #category : 'accessing' }
JinjaTemplate >> root [

	^ root
]

{ #category : 'initialization' }
JinjaTemplate >> setSource: aString name: aNameOrNil environment: anEnvironment [

	environment := anEnvironment.
	name := aNameOrNil.
	self bind: aString
]

{ #category : 'accessing' }
JinjaTemplate >> source [

	^ source
]
