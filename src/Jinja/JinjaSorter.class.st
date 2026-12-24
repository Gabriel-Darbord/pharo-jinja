"
I sort an array of associations by their keys, as the values of a template compare them. Equal keys keep their order.

Up to 63 elements I compare the same ones in the same order as `list.sort` of Python 3.13 does. So a list whose elements can not all be compared, such as `[1, ""a"", none]`, gives the same error, and a list with `nan` the same order. A longer array is sorted by Pharo, which compares in another order.

```smalltalk
(JinjaTemplate fromString: '{{ [3, 1, 2] | sort }}') render.
	""'[1, 2, 3]'""
```
"
Class {
	#name : 'JinjaSorter',
	#superclass : 'Object',
	#instVars : [
		'run',
		'pairs'
	],
	#category : 'Jinja-Filters',
	#package : 'Jinja',
	#tag : 'Filters'
}

{ #category : 'instance creation' }
JinjaSorter class >> in: aRun [

	^ self new setRun: aRun
]

{ #category : 'accessing' }
JinjaSorter class >> maximumInsertions [
	"Answer the size up to which Python sorts by insertion."

	^ 63
]

{ #category : 'private' }
JinjaSorter >> ascendingSizeFrom: aSize [

	| size |
	size := aSize.
	[ size < pairs size and: [ (self is: size + 1 before: size) not ] ] whileTrue: [ size := size + 1 ].
	^ size
]

{ #category : 'private' }
JinjaSorter >> descendingSizeFrom: aSize [
	"Elements that are equal are turned around, because all of the run is turned around later."

	| size start |
	size := start := aSize.
	[ size < pairs size ] whileTrue: [
			(self is: size + 1 before: size)
				ifTrue: [
						self reverseFrom: start to: size.
						start := size + 1 ]
				ifFalse: [
						(self is: size before: size + 1) ifTrue: [
								self reverseFrom: start to: size.
								^ size ] ].
			size := size + 1 ].
	self reverseFrom: start to: size.
	^ size
]

{ #category : 'private' }
JinjaSorter >> insertFrom: anIndex [
	"The elements before the index are sorted. Put each other one behind the last that is not greater."

	anIndex to: pairs size do: [ :index |
			| pair low high |
			pair := pairs at: index.
			low := 1.
			high := index.
			[ low < high ] whileTrue: [
					| middle |
					middle := low + high // 2.
					(run is: pair key lessThan: (pairs at: middle) key)
						ifTrue: [ high := middle ]
						ifFalse: [ low := middle + 1 ] ].
			index to: low + 1 by: -1 do: [ :each | pairs at: each put: (pairs at: each - 1) ].
			pairs at: low put: pair ]
]

{ #category : 'private' }
JinjaSorter >> is: anIndex before: anotherIndex [

	^ run is: (pairs at: anIndex) key lessThan: (pairs at: anotherIndex) key
]

{ #category : 'private' }
JinjaSorter >> reverseFrom: start to: stop [

	0 to: stop - start - 1 // 2 do: [ :offset | pairs swap: start + offset with: stop - offset ]
]

{ #category : 'initialization' }
JinjaSorter >> setRun: aRun [

	run := aRun
]

{ #category : 'sorting' }
JinjaSorter >> sort: anArray [
	"Answer a sorted copy."

	anArray size > self class maximumInsertions ifTrue: [ ^ anArray sorted: [ :a :b | (run is: b key lessThan: a key) not ] ].
	pairs := anArray copy.
	pairs size > 1 ifTrue: [ self insertFrom: self sortedSize + 1 ].
	^ pairs
]

{ #category : 'private' }
JinjaSorter >> sortedSize [
	"Answer how many elements at the beginning are sorted. When they go down, turn them around first. This is `count_run` of Python."

	| size |
	size := self ascendingSizeFrom: 1.
	size = pairs size ifTrue: [ ^ size ].
	size > 1 ifTrue: [
			(self is: 1 before: size) ifTrue: [ ^ size ].
			self reverseFrom: 1 to: size ].
	size := self descendingSizeFrom: size + 1.
	self reverseFrom: 1 to: size.
	^ self ascendingSizeFrom: size
]
