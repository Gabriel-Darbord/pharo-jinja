Extension { #name : 'JinjaRun' }

{ #category : '*Jinja-Inspector' }
JinjaRun >> inspectionTemplate: aBuilder [
	"In a debugger, this shows where the rendering is."

	<inspectorPresentationOrder: 0 title: 'Template'>
	^ (JinjaPanes on: aBuilder) source: template source line: lineNumber
]

{ #category : '*Jinja-Inspector' }
JinjaRun >> inspectionTemplateContext: aContext [

	aContext active: template isNotNil
]
