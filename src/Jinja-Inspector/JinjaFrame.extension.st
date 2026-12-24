Extension { #name : 'JinjaFrame' }

{ #category : '*Jinja-Inspector' }
JinjaFrame >> inspectionTemplate: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Template'>
	^ run inspectionTemplate: aBuilder
]

{ #category : '*Jinja-Inspector' }
JinjaFrame >> inspectionTemplateContext: aContext [

	run inspectionTemplateContext: aContext
]
