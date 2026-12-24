Extension { #name : 'SmallDictionary' }

{ #category : '*Jinja' }
SmallDictionary >> asJinjaValue [

	^ self
]

{ #category : '*Jinja' }
SmallDictionary >> jinjaType [

	^ JinjaMappingType instance
]
