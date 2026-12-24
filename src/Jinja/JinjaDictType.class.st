"
I know the dictionaries that a template has made. Unlike the ones of the program, a template can change them, and they compare their keys as Python does.
"
Class {
	#name : 'JinjaDictType',
	#superclass : 'JinjaMappingType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'accessing' }
JinjaDictType >> in: aDictionary at: aKey ifAbsent: aBlock [

	^ (aDictionary at: aKey ifAbsent: [ ^ aBlock value ]) asJinjaValue
]
