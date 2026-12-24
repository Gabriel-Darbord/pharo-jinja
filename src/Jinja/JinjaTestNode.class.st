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

{ #category : 'accessing' }
JinjaTestNode >> name [

	^ name
]

{ #category : 'accessing' }
JinjaTestNode >> name: anObject [

	name := anObject
]
