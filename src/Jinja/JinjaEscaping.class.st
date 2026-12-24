"
I say whether values are escaped at this moment of a rendering. The block `autoescape` changes me, and all contexts that come from the same one share me.
"
Class {
	#name : 'JinjaEscaping',
	#superclass : 'Object',
	#instVars : [
		'isActive'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JinjaEscaping class >> active: aBoolean [

	^ self new isActive: aBoolean
]

{ #category : 'accessing' }
JinjaEscaping >> isActive [

	^ isActive
]

{ #category : 'accessing' }
JinjaEscaping >> isActive: anObject [

	isActive := anObject
]
