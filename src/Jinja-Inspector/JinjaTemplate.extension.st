Extension { #name : 'JinjaTemplate' }

{ #category : '*Jinja-Inspector' }
JinjaTemplate >> inspectionNeeds: aBuilder [

	<inspectorPresentationOrder: 2 title: 'Needs'>
	^ (JinjaPanes on: aBuilder) table: self requirements rows columns: #( 'Kind' 'Name' )
]

{ #category : '*Jinja-Inspector' }
JinjaTemplate >> inspectionParts: aBuilder [

	<inspectorPresentationOrder: 1 title: 'Parts'>
	^ (JinjaPanes on: aBuilder) treeOf: self
]

{ #category : '*Jinja-Inspector' }
JinjaTemplate >> inspectionSource: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Source'>
	^ (JinjaPanes on: aBuilder) text: source
]
