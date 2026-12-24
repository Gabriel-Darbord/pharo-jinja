"
I am a value that is written in the template, such as `42`, or that was computed before it runs.
"
Class {
	#name : 'JinjaConstantNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'value'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaConstantNode >> addTemplatesTo: aRequirements [

	value jinjaType isText ifTrue: [ aRequirements addTemplate: value ]
]

{ #category : 'binding' }
JinjaConstantNode >> bindIn: aScope [

	
]

{ #category : 'testing' }
JinjaConstantNode >> isConstant [

	^ true
]

{ #category : 'accessing' }
JinjaConstantNode >> kindName [

	^ 'const'
]

{ #category : 'evaluating' }
JinjaConstantNode >> value [

	^ value
]

{ #category : 'accessing' }
JinjaConstantNode >> value: anObject [

	value := anObject
]

{ #category : 'running' }
JinjaConstantNode >> valueIn: aFrame [

	^ value
]
