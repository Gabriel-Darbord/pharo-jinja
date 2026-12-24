"
I am `value is name(arguments)`.
"
Class {
	#name : 'JinjaTestNode',
	#superclass : 'JinjaLookupNode',
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaTestNode >> addRequirementsTo: aRequirements [

	aRequirements addTest: name
]

{ #category : 'accessing' }
JinjaTestNode >> directNodeClass [

	^ JinjaDirectTestNode
]

{ #category : 'accessing' }
JinjaTestNode >> kind [

	^ #tests
]

{ #category : 'accessing' }
JinjaTestNode >> kindName [

	^ 'test'
]
