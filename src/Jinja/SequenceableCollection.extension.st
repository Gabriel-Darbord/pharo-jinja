Extension { #name : 'SequenceableCollection' }

{ #category : '*Jinja' }
SequenceableCollection >> asJinjaValue [

	^ self
]

{ #category : '*Jinja' }
SequenceableCollection >> jinjaType [

	^ JinjaListType instance
]
