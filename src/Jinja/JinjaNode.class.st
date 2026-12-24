"
I am a part of a template that was read. A template is a tree of nodes, which JinjaParser makes.

I am used in three steps:

- `gatherSymbols:` tells which names I read and set. JinjaSymbols explains why this is needed.
- `bindIn:` finds the place of each name, and checks what can be checked before the template runs.
- My statements then do their work in `runIn:`, and my expressions answer their value in `valueIn:`. Both take the JinjaFrame that holds the values of the names.

```smalltalk
Array streamContents: [ :classes |
	(JinjaParser on: '{% if a %}{{ a }}{% endif %}') parse allNodesDo: [ :each | classes nextPut: each class ] ].
	""{JinjaIfNode. JinjaNameNode. JinjaOutputNode. JinjaNameNode}""
```
"
Class {
	#name : 'JinjaNode',
	#superclass : 'Object',
	#instVars : [
		'lineNumber',
		'position'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'instance creation' }
JinjaNode class >> at: aTokenOrNode [
	"Answer a node that starts where the token or the other node does."

	^ self new
		  lineNumber: aTokenOrNode lineNumber;
		  position: aTokenOrNode position;
		  yourself
]

{ #category : 'enumerating' }
JinjaNode class >> undeclared: names in: nodes [
	"Answer those of the names that the nodes read without setting them first."

	| found candidates |
	found := Set new.
	candidates := names asSet.
	nodes do: [ :each | each collectUndeclared: candidates into: found ].
	^ found
]

{ #category : 'accessing' }
JinjaNode >> addRequirementsTo: aRequirements [
	"Tell what I need that the template does not hold."

]

{ #category : 'accessing' }
JinjaNode >> addTemplatesTo: aRequirements [
	"I give the name of a template, or several names. Mostly it is not known before I am computed."

	aRequirements noteComputedTemplate
]

{ #category : 'enumerating' }
JinjaNode >> allNodesDo: aBlock [
	"Evaluate the block for all nodes inside of me."

	self childrenDo: [ :each |
			aBlock value: each.
			each allNodesDo: aBlock ]
]

{ #category : 'binding' }
JinjaNode >> analyzeIn: aSymbols [
	"Tell the scope that I make which names my parts read and set."

	self childrenDo: [ :each | each gatherIn: aSymbols ]
]

{ #category : 'enumerating' }
JinjaNode >> anyNode: aBlock [

	self allNodesDo: [ :each | (aBlock value: each) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'enumerating' }
JinjaNode >> childrenDo: aBlock [
	"Evaluate the block for each of my parts, in the order in which they are run."

	
]

{ #category : 'binding' }
JinjaNode >> collectUndeclared: names into: found [
	"Add to the set those of the names that I read before I set them. Names that are set are taken out of the first set."

	self childrenDo: [ :each | each collectUndeclared: names into: found ]
]

{ #category : 'copying' }
JinjaNode >> copyPart: anObject [
	"Copy a node, or nodes in arrays and in the associations of keywords. Another object does not change."

	(anObject isKindOf: JinjaNode) ifTrue: [ ^ anObject copyTree ].
	anObject isArray ifTrue: [ ^ anObject collect: [ :each | self copyPart: each ] ].
	(anObject isKindOf: Association) ifTrue: [ ^ anObject key -> (self copyPart: anObject value) ].
	^ anObject
]

{ #category : 'copying' }
JinjaNode >> copyTree [
	"Nodes change when they are bound, so a node that is used in two places needs a copy for one of them, with all that is below it."

	| copy |
	copy := self shallowCopy.
	1 to: self class instSize do: [ :index | copy instVarAt: index put: (self copyPart: (self instVarAt: index)) ].
	^ copy
]

{ #category : 'testing' }
JinjaNode >> endsBody [
	"Answer whether the nodes after me can never run."

	^ false
]

{ #category : 'binding' }
JinjaNode >> gatherIn: aSymbols [
	"Tell the scope around me which names I read and set."

	self childrenDo: [ :each | each gatherIn: aSymbols ]
]

{ #category : 'testing' }
JinjaNode >> isAssignable [
	"Answer whether `set` or `for` can give me a value."

	^ false
]

{ #category : 'testing' }
JinjaNode >> isAssignmentTo: aString [
	"Answer whether I give a value to the name."

	^ false
]

{ #category : 'testing' }
JinjaNode >> isBlank [

	^ false
]

{ #category : 'testing' }
JinjaNode >> isCall [

	^ false
]

{ #category : 'testing' }
JinjaNode >> isConstant [
	"Answer whether my value can be computed before the template is rendered."

	^ false
]

{ #category : 'testing' }
JinjaNode >> isData [
	"Answer whether I am the text between two tags."

	^ false
]

{ #category : 'testing' }
JinjaNode >> isExtends [

	^ false
]

{ #category : 'testing' }
JinjaNode >> isNamedBlock [
	"Answer whether I am a `block`, which a template that extends mine can replace."

	^ false
]

{ #category : 'testing' }
JinjaNode >> isSlice [

	^ false
]

{ #category : 'accessing' }
JinjaNode >> kindName [
	"Answer what Jinja calls a node like me."

	^ self class name allButFirst: 5
]

{ #category : 'accessing' }
JinjaNode >> lineNumber [

	^ lineNumber
]

{ #category : 'accessing' }
JinjaNode >> lineNumber: anObject [

	lineNumber := anObject
]

{ #category : 'accessing' }
JinjaNode >> position [

	^ position
]

{ #category : 'accessing' }
JinjaNode >> position: anObject [

	position := anObject
]
