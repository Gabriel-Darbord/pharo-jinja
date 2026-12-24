Extension { #name : 'JinjaContext' }

{ #category : '*Jinja-Inspector' }
JinjaContext >> inspectionVariables: aBuilder [
	"Functions of the environment are left out."

	<inspectorPresentationOrder: 0 title: 'Variables'>
	| all |
	all := self allVariables associations reject: [ :each | (self environment globals at: each key ifAbsent: [ nil ]) == each value and: [ each value isNotNil ] ].
	^ (JinjaPanes on: aBuilder) table: (all collect: [ :each | { each key. (each value printString truncateWithElipsisTo: 100) } ]) columns: #( 'Name' 'Value' )
]
