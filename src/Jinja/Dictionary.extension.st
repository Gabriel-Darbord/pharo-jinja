Extension { #name : 'Dictionary' }

{ #category : '*Jinja' }
Dictionary >> asJinjaValue [

	^ self
]

{ #category : '*Jinja' }
Dictionary >> jinjaType [

	^ JinjaMappingType instance
]
