"
I am a node whose body is run by a call, with arguments.
"
Class {
	#name : 'JinjaCallableNode',
	#superclass : 'JinjaStatementNode',
	#instVars : [
		'arguments',
		'defaults',
		'body',
		'routine',
		'argumentIndexes',
		'callerIndex',
		'keywordsIndex',
		'moreIndex',
		'declaresCaller'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaCallableNode >> argumentIndexes [

	^ argumentIndexes
]

{ #category : 'accessing' }
JinjaCallableNode >> argumentNames [

	^ arguments collect: [ :each | each name ]
]

{ #category : 'accessing' }
JinjaCallableNode >> arguments [

	^ arguments
]

{ #category : 'accessing' }
JinjaCallableNode >> arguments: anObject [

	arguments := anObject
]

{ #category : 'binding' }
JinjaCallableNode >> bindBodyIn: aScope [
	"The binding follows `macro_body` of Jinja's compiler."

	| scope |
	self checkArgumentsIn: aScope.
	routine := (JinjaRoutine named: (self name ifNil: [ 'caller' ]) in: aScope routine) template: aScope routine template.
	scope := aScope innerIn: routine.
	scope checksExtends: false.
	self analyzeIn: scope symbols.
	self declareSpecialNamesIn: scope.
	routine loads: scope loads.
	argumentIndexes := arguments collect: [ :each | scope indexOf: each name ].
	defaults := defaults collect: [ :each | each bindIn: scope ].
	body := scope bindAll: body
]

{ #category : 'accessing' }
JinjaCallableNode >> body [

	^ body
]

{ #category : 'accessing' }
JinjaCallableNode >> body: anObject [

	body := anObject
]

{ #category : 'accessing' }
JinjaCallableNode >> callerIndex [

	^ callerIndex
]

{ #category : 'binding' }
JinjaCallableNode >> checkArgumentsIn: aScope [

	| names |
	names := JinjaNameSet new.
	arguments do: [ :each |
			(names includes: each name) ifTrue: [
				aScope error: ('duplicate argument {1} in function definition' format: { (JinjaText quote: each name) }) at: each ].
			names add: each name ]
]

{ #category : 'binding' }
JinjaCallableNode >> checkCallerIn: aScope [

	(self argumentNames indexOf: 'caller') > (arguments size - defaults size) ifFalse: [
			aScope
				error: 'When defining macros or call blocks the special "caller" argument must be omitted or be given a default.'
				at: self
				class: JinjaAssertionError ]
]

{ #category : 'binding' }
JinjaCallableNode >> declareSpecialNamesIn: aScope [
	"The body sees `caller`, `kwargs` and `varargs` when it reads them."

	| names used |
	names := self argumentNames.
	declaresCaller := names includes: 'caller'.
	used := JinjaNode undeclared: #( 'caller' 'kwargs' 'varargs' ) in: body.
	(used includes: 'caller') ifTrue: [
			declaresCaller
				ifTrue: [ self checkCallerIn: aScope ]
				ifFalse: [ callerIndex := (aScope symbols declare: 'caller') index ] ].
	((used includes: 'kwargs') and: [ (names includes: 'kwargs') not ]) ifTrue: [
		keywordsIndex := (aScope symbols declare: 'kwargs') index ].
	((used includes: 'varargs') and: [ (names includes: 'varargs') not ]) ifTrue: [
		moreIndex := (aScope symbols declare: 'varargs') index ]
]

{ #category : 'accessing' }
JinjaCallableNode >> declaresCaller [

	^ declaresCaller
]

{ #category : 'running' }
JinjaCallableNode >> defaultAt: anIndex in: aFrame [

	| first name |
	first := arguments size - defaults size.
	anIndex > first ifTrue: [ ^ (defaults at: anIndex - first) valueIn: aFrame ].
	name := (arguments at: anIndex) name.
	^ aFrame run environment undefinedClass
		  hint: ('parameter {1} was not provided' format: { (JinjaText quote: name) })
		  object: JinjaMissing
		  name: name
]

{ #category : 'accessing' }
JinjaCallableNode >> defaults [

	^ defaults
]

{ #category : 'accessing' }
JinjaCallableNode >> defaults: anObject [

	defaults := anObject
]

{ #category : 'accessing' }
JinjaCallableNode >> keywordsIndex [

	^ keywordsIndex
]

{ #category : 'accessing' }
JinjaCallableNode >> moreIndex [

	^ moreIndex
]

{ #category : 'accessing' }
JinjaCallableNode >> name [
	"Answer the name of the macro, or nil for the body of a call."

	^ nil
]

{ #category : 'accessing' }
JinjaCallableNode >> routine [

	^ routine
]

{ #category : 'running' }
JinjaCallableNode >> runBodyIn: aFrame [
	"Compute the arguments that are missing, then run the body."

	aFrame loadAll: routine loads.
	1 to: arguments size do: [ :index |
			(aFrame at: (argumentIndexes at: index)) == JinjaMissing ifTrue: [
				aFrame at: (argumentIndexes at: index) put: (self defaultAt: index in: aFrame) ] ].
	aFrame runAll: body
]

{ #category : 'testing' }
JinjaCallableNode >> usesCaller [
	"Answer whether my body reads a `caller` that is none of my arguments."

	^ callerIndex isNotNil
]
