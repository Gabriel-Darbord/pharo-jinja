"
I am what `items()` of a dictionary answers: a tuple of the key and the value for each element.
"
Class {
	#name : 'JinjaItemsView',
	#superclass : 'JinjaDictView',
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'accessing' }
JinjaItemsView >> elementFor: aKey [

	^ JinjaTuple with: aKey with: (dictionary jinjaType in: dictionary at: aKey ifAbsent: [ JinjaMissing ])
]

{ #category : 'template' }
JinjaItemsView >> includes: aValue in: aRun [
	"Only a tuple of two can be in me. I look for the first, and compare the second."

	| found |
	(aValue jinjaType isTuple and: [ aValue size = 2 ]) ifFalse: [ ^ false ].
	found := dictionary jinjaType in: dictionary at: aValue first ifAbsent: [ ^ false ].
	^ aRun is: found sameAs: aValue second
]

{ #category : 'methods' }
JinjaItemsView >> isDisjointFrom: anObject in: aRun [

	<jinjaMethod: 'isdisjoint' arguments: #( other #/ )>
	^ self is: anObject disjointIn: aRun
]

{ #category : 'accessing' }
JinjaItemsView >> pythonName [

	^ 'dict_items'
]

{ #category : 'accessing' }
JinjaItemsView >> reverseIteratorName [

	^ 'dict_reverseitemiterator'
]
