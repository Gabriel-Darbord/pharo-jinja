Extension { #name : 'JinjaChatTemplate' }

{ #category : '*Jinja-Inspector' }
JinjaChatTemplate >> inspectionSource: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Source'>
	^ (JinjaPanes on: aBuilder) text: self source
]
