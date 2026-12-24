Extension { #name : 'JinjaError' }

{ #category : '*Jinja-Inspector' }
JinjaError >> inspectionTemplate: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Template'>
	^ (JinjaPanes on: aBuilder) source: templateSource line: lineNumber
]

{ #category : '*Jinja-Inspector' }
JinjaError >> inspectionTemplateContext: aContext [
	"Without a source there is nothing to show."

	aContext active: templateSource isNotNil
]
