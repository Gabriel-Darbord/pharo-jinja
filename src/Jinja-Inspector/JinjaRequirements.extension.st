Extension { #name : 'JinjaRequirements' }

{ #category : '*Jinja-Inspector' }
JinjaRequirements >> inspectionRows: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Needs'>
	^ (JinjaPanes on: aBuilder) table: self rows columns: #( 'Kind' 'Name' )
]

{ #category : '*Jinja-Inspector' }
JinjaRequirements >> rows [
	"A pair of texts for each thing that is needed: what it is, and its name."

	| rows |
	rows := {
		        ('variable' -> self variables).
		        ('template' -> self templates).
		        ('filter' -> self filters).
		        ('test' -> self tests).
		        ('function' -> self functions) } flatCollect: [ :each | each value collect: [ :name | { each key. name } ] ].
	hasComputedTemplates ifFalse: [ ^ rows ].
	^ rows copyWith: #( 'template' '(known when it runs)' )
]
