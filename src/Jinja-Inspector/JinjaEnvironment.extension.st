Extension { #name : 'JinjaEnvironment' }

{ #category : '*Jinja-Inspector' }
JinjaEnvironment >> inspectionFunctions: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Functions'>
	^ (JinjaPanes on: aBuilder)
		  table: (self inspectionRowsOf: filters kind: 'filter') , (self inspectionRowsOf: tests kind: 'test')
		  columns: #( 'Kind' 'Name' 'Parameters' )
]

{ #category : '*Jinja-Inspector' }
JinjaEnvironment >> inspectionGlobals: aBuilder [

	<inspectorPresentationOrder: 1 title: 'Globals'>
	^ (JinjaPanes on: aBuilder)
		  table: ((globals associations sorted: [ :a :b | a key <= b key ]) collect: [ :each | { each key. (each value printString truncateWithElipsisTo: 100) } ])
		  columns: #( 'Name' 'Value' )
]

{ #category : '*Jinja-Inspector' }
JinjaEnvironment >> inspectionRowsOf: functions kind: aString [

	^ (functions associations sorted: [ :a :b | a key <= b key ]) collect: [ :each | { aString. each key. each value inspectionParameters } ]
]
