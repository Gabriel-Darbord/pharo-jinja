"
I give a variable its first value when a scope begins. My subclasses say where the value comes from.
"
Class {
	#name : 'JinjaLoad',
	#superclass : 'Object',
	#instVars : [
		'index'
	],
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'accessing' }
JinjaLoad >> contextName [
	"Answer the name that is read from the context, or nil."

	^ nil
]

{ #category : 'accessing' }
JinjaLoad >> index [

	^ index
]

{ #category : 'accessing' }
JinjaLoad >> index: anObject [

	index := anObject
]

{ #category : 'testing' }
JinjaLoad >> isParameter [

	^ false
]

{ #category : 'running' }
JinjaLoad >> loadIn: aFrame [

	self subclassResponsibility
]
