Extension { #name : 'JinjaConversation' }

{ #category : '*Jinja-Inspector' }
JinjaConversation >> inspectionMessages: aBuilder [
	"The messages as the template sees them."

	<inspectorPresentationOrder: 1 title: 'Messages'>
	| rows |
	rows := self preparedMessages collect: [ :each |
		        { (each at: 'role' ifAbsent: [ '' ]) asString. (each at: 'content' ifAbsent: [ '' ]) asString } ].
	^ (JinjaPanes on: aBuilder) table: rows columns: #( 'Role' 'Content' )
]

{ #category : '*Jinja-Inspector' }
JinjaConversation >> inspectionMessagesContext: aContext [

	aContext active: messages isNotEmpty
]

{ #category : '*Jinja-Inspector' }
JinjaConversation >> inspectionText: aBuilder [
	"A conversation that the template refuses shows the error."

	<inspectorPresentationOrder: 0 title: 'Text'>
	^ (JinjaPanes on: aBuilder) text: ([ self text ] on: JinjaError do: [ :error | error description ])
]
