Extension { #name : 'OrderedDictionary' }

{ #category : '*Jinja' }
OrderedDictionary >> asJinjaValue [

	^ self
]

{ #category : '*Jinja' }
OrderedDictionary >> jinjaType [

	^ JinjaMappingType instance
]
