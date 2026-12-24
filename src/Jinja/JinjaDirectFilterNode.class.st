"
I send the message of a built-in filter to the `JinjaFilters` of the rendering.
"
Class {
	#name : 'JinjaDirectFilterNode',
	#superclass : 'JinjaDirectNode',
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JinjaDirectFilterNode >> receiverIn: aContext [

	^ aContext filters
]
