"
I read the variable from the context: the data of the caller, or a global of the environment.
"
Class {
	#name : 'JinjaContextLoad',
	#superclass : 'JinjaLoad',
	#instVars : [
		'name'
	],
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'running' }
JinjaContextLoad >> loadIn: aFrame [

	aFrame at: index put: (aFrame context valueNamed: name)
]

{ #category : 'accessing' }
JinjaContextLoad >> name [

	^ name
]

{ #category : 'accessing' }
JinjaContextLoad >> name: anObject [

	name := anObject
]
