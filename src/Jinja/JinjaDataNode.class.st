"
I am the text between the tags.
"
Class {
	#name : 'JinjaDataNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'text'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaDataNode >> bindIn: aScope [

	
]

{ #category : 'binding' }
JinjaDataNode >> followedBy: aDataNode [

	^ (self class at: self) text: text , aDataNode text
]

{ #category : 'testing' }
JinjaDataNode >> isBlank [

	^ text allSatisfy: [ :each | JinjaText isSpace: each ]
]

{ #category : 'testing' }
JinjaDataNode >> isData [

	^ true
]

{ #category : 'running' }
JinjaDataNode >> runIn: aFrame [

	aFrame run write: text.
	^ nil
]

{ #category : 'accessing' }
JinjaDataNode >> text [

	^ text
]

{ #category : 'accessing' }
JinjaDataNode >> text: anObject [

	text := anObject
]
