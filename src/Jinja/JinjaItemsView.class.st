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

{ #category : 'accessing' }
JinjaItemsView >> pythonName [

	^ 'dict_items'
]

{ #category : 'accessing' }
JinjaItemsView >> reverseIteratorName [

	^ 'dict_reverseitemiterator'
]
