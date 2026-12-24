"
I am one of the views of a dictionary: its keys, its values, or pairs of both.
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
