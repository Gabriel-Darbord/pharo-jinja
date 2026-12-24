Extension { #name : 'Set' }

{ #category : '*Jinja' }
Set >> asJinjaValue [

	^ self
]

{ #category : '*Jinja' }
Set >> jinjaType [

	^ JinjaSetType instance
]
