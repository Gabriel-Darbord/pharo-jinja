"
I am a whole template.
"
Class {
	#name : 'JinjaTemplateNode',
	#superclass : 'JinjaNode',
	#instVars : [
		'body'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaTemplateNode >> body [

	^ body
]

{ #category : 'accessing' }
JinjaTemplateNode >> body: anObject [

	body := anObject
]

{ #category : 'enumerating' }
JinjaTemplateNode >> childrenDo: aBlock [

	body do: aBlock
]
