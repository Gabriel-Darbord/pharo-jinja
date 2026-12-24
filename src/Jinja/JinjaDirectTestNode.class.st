"
I send the message of a built-in test to the `JinjaTests` of the rendering.
"
Class {
	#name : 'JinjaDirectTestNode',
	#superclass : 'JinjaDirectNode',
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JinjaDirectTestNode >> receiverIn: aContext [

	^ aContext tests
]
