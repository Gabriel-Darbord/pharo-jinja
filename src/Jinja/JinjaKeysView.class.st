"
I am what `keys()` of a dictionary answers. I compare and combine as a set does, as in Python.
"
Class {
	#name : 'JinjaKeysView',
	#superclass : 'JinjaDictView',
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'accessing' }
JinjaKeysView >> elementFor: aKey [

	^ aKey
]

{ #category : 'template' }
JinjaKeysView >> includes: aValue in: aRun [

	^ dictionary jinjaType does: dictionary contain: aValue in: aRun
]

{ #category : 'methods' }
JinjaKeysView >> isDisjointFrom: anObject in: aRun [

	<jinjaMethod: 'isdisjoint' arguments: #( other #/ )>
	^ self is: anObject disjointIn: aRun
]

{ #category : 'accessing' }
JinjaKeysView >> pythonName [

	^ 'dict_keys'
]

{ #category : 'accessing' }
JinjaKeysView >> reverseIteratorName [

	^ 'dict_reversekeyiterator'
]
