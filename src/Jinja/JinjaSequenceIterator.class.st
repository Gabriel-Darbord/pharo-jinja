"
I give the elements of a sequence by index. An element that is added while I run is seen, as in Python.
"
Class {
	#name : 'JinjaSequenceIterator',
	#superclass : 'JinjaIterator',
	#instVars : [
		'elements',
		'position',
		'pythonName'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaSequenceIterator class >> on: aSequence [

	^ self new setElements: aSequence
]

{ #category : 'accessing' }
JinjaSequenceIterator >> next [

	position >= elements size ifTrue: [ ^ JinjaMissing ].
	position := position + 1.
	^ (elements at: position) asJinjaValue
]

{ #category : 'accessing' }
JinjaSequenceIterator >> pythonName [

	^ pythonName ifNil: [ super pythonName ]
]

{ #category : 'accessing' }
JinjaSequenceIterator >> pythonName: aString [

	pythonName := aString
]

{ #category : 'initialization' }
JinjaSequenceIterator >> setElements: aSequence [

	elements := aSequence.
	position := 0
]
