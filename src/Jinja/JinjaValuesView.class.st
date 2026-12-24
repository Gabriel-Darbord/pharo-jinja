"
I am what `values()` of a dictionary answers.
"
Class {
	#name : 'JinjaValuesView',
	#superclass : 'JinjaDictView',
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'accessing' }
JinjaValuesView >> elementFor: aKey [

	^ dictionary jinjaType in: dictionary at: aKey ifAbsent: [ JinjaMissing ]
]

{ #category : 'testing' }
JinjaValuesView >> isSetLike [

	^ false
]

{ #category : 'accessing' }
JinjaValuesView >> pythonName [

	^ 'dict_values'
]

{ #category : 'accessing' }
JinjaValuesView >> reverseIteratorName [

	^ 'dict_reversevalueiterator'
]
