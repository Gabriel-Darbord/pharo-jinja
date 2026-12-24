"
I give the elements of a value one after the other, and `JinjaMissing` when there are no more. I only go forward, and only once, as an iterator of Python.

What a filter such as `map` or `select` answers is one of my subclasses: nothing is computed before a loop, or a filter such as `list`, asks for it.
"
Class {
	#name : 'JinjaIterator',
	#superclass : 'JinjaObject',
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'enumerating' }
JinjaIterator >> do: aBlock [

	| each |
	[ (each := self next) == JinjaMissing ] whileFalse: [ aBlock value: each ]
]

{ #category : 'testing' }
JinjaIterator >> isIterable [

	^ true
]

{ #category : 'accessing' }
JinjaIterator >> iteratorIn: aRun [

	^ self
]

{ #category : 'accessing' }
JinjaIterator >> next [
	"Answer the next element, or JinjaMissing at the end."

	self subclassResponsibility
]

{ #category : 'enumerating' }
JinjaIterator >> nextThat: aBlock [
	"Answer the next element for which the block is true, or JinjaMissing."

	self do: [ :each | (aBlock value: each) ifTrue: [ ^ each ] ].
	^ JinjaMissing
]

{ #category : 'accessing' }
JinjaIterator >> pythonName [

	^ 'generator'
]

{ #category : 'converting' }
JinjaIterator >> toArray [
	"Answer all elements that are left."

	^ Array streamContents: [ :stream | self do: [ :each | stream nextPut: each ] ]
]
