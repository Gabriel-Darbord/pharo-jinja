"
I am one of the views of a dictionary: its keys, its values, or pairs of both.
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

{ #category : 'testing' }
JinjaKeysView >> includes: aValue in: aRun [

	^ dictionary jinjaType does: dictionary contain: aValue in: aRun
]

{ #category : 'accessing' }
JinjaKeysView >> pythonName [

	^ 'dict_keys'
]
