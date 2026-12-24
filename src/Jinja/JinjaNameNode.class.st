"
I am a name. My `mode` is #load where I am read, #store where I am set, and #param where I am the argument of a macro.
"
Class {
	#name : 'JinjaNameNode',
	#superclass : 'JinjaExpressionNode',
	#instVars : [
		'name',
		'mode'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaNameNode >> bindIn: aScope [

	^ aScope accessTo: name from: self
]

{ #category : 'binding' }
JinjaNameNode >> bindTargetIn: aScope [

	^ aScope accessTo: name from: self
]

{ #category : 'binding' }
JinjaNameNode >> collectUndeclared: names into: found [

	(mode == #load and: [ names includes: name ])
		ifTrue: [ found add: name ]
		ifFalse: [ names remove: name ifAbsent: [ ] ]
]

{ #category : 'binding' }
JinjaNameNode >> declareIn: aSymbols [

	aSymbols declare: name
]

{ #category : 'binding' }
JinjaNameNode >> gatherIn: aSymbols [

	mode == #load ifTrue: [ ^ aSymbols load: name ].
	mode == #store ifTrue: [ ^ aSymbols store: name ].
	aSymbols declare: name
]

{ #category : 'testing' }
JinjaNameNode >> isAssignable [

	^ (#( 'true' 'false' 'none' 'True' 'False' 'None' ) includes: name) not
]

{ #category : 'testing' }
JinjaNameNode >> isAssignmentTo: aString [

	^ mode == #store and: [ name = aString ]
]

{ #category : 'accessing' }
JinjaNameNode >> kindName [

	^ 'name'
]

{ #category : 'accessing' }
JinjaNameNode >> mode [

	^ mode
]

{ #category : 'accessing' }
JinjaNameNode >> mode: anObject [

	mode := anObject
]

{ #category : 'accessing' }
JinjaNameNode >> name [

	^ name
]

{ #category : 'accessing' }
JinjaNameNode >> name: anObject [

	name := anObject
]

{ #category : 'accessing' }
JinjaNameNode >> targetNames [

	^ { name }
]
