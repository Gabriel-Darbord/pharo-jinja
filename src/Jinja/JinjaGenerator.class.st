"
I ask a block for each next element. The block answers `JinjaMissing` when there are no more.

```smalltalk
| count |
count := 0.
(JinjaGenerator on: [ (count := count + 1) > 3 ifTrue: [ JinjaMissing ] ifFalse: [ count ] ]) toArray
	""#(1 2 3)""
```
"
Class {
	#name : 'JinjaGenerator',
	#superclass : 'JinjaIterator',
	#instVars : [
		'block',
		'isDone'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaGenerator class >> on: aBlock [

	^ self new setBlock: aBlock
]

{ #category : 'instance creation' }
JinjaGenerator class >> over: aBlock [
	"The block answers the iterator whose elements I give. It runs when the first one is asked for."

	| iterator |
	^ self on: [ (iterator ifNil: [ iterator := aBlock value ]) next ]
]

{ #category : 'accessing' }
JinjaGenerator >> next [

	| value |
	isDone ifTrue: [ ^ JinjaMissing ].
	isDone := true.
	value := block value.
	isDone := value == JinjaMissing.
	^ value
]

{ #category : 'initialization' }
JinjaGenerator >> setBlock: aBlock [

	block := aBlock.
	isDone := false
]
