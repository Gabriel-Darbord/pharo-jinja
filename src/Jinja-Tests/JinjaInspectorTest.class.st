"
I test the panes of the inspector.
"
Class {
	#name : 'JinjaInspectorTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Environment',
	#package : 'Jinja-Tests',
	#tag : 'Environment'
}

{ #category : 'private' }
JinjaInspectorTest >> builder [

	^ SpPresenter new
]

{ #category : 'private' }
JinjaInspectorTest >> isActive: aSelector of: anObject [

	| context |
	context := StInspectionContext new.
	anObject perform: aSelector with: context.
	^ context isActive
]

{ #category : 'private' }
JinjaInspectorTest >> markedTextOf: aPane [

	^ aPane text copyFrom: aPane selectionInterval first to: aPane selectionInterval last
]

{ #category : 'private' }
JinjaInspectorTest >> rowsOf: aTable [
	"The table as its texts, row by row."

	^ aTable items asArray collect: [ :row | aTable columns asArray collect: [ :column | column readObject: row ] ]
]

{ #category : 'tests' }
JinjaInspectorTest >> testConversation [

	| chat conversation |
	chat := JinjaChatTemplate fromString: '{% for m in messages %}[{{ m.role }}] {{ m.content }}{% endfor %}'.
	conversation := chat conversation
		                user: 'Hi';
		                yourself.
	self assert: (chat inspectionSource: self builder) text equals: chat source.
	self assert: (conversation inspectionText: self builder) text equals: '[user] Hi'.
	self assert: (self rowsOf: (conversation inspectionMessages: self builder)) equals: #( #( 'user' 'Hi' ) )
]

{ #category : 'tests' }
JinjaInspectorTest >> testConversationThatIsRefused [

	| conversation |
	conversation := (JinjaChatTemplate fromString: '{{ raise_exception("No user") }}') conversation
		                system: 'Hi';
		                yourself.
	self assert: (conversation inspectionText: self builder) text equals: 'line 1: No user'
]

{ #category : 'tests' }
JinjaInspectorTest >> testEnvironment [

	self assert: ((self rowsOf: (environment inspectionFunctions: self builder)) includes:
			 #( 'filter' 'truncate' 's, length, killwords, end, leeway' )).
	self assert: ((self rowsOf: (environment inspectionGlobals: self builder)) anySatisfy: [ :each | each first = 'range' ])
]

{ #category : 'tests' }
JinjaInspectorTest >> testError [

	| error pane |
	error := self errorOf: (String lf join: #( 'one' '{{ 1 / zero }}' 'three' )) with: { ('zero' -> 0) } asDictionary.
	pane := error inspectionTemplate: self builder.
	self assert: pane text lines size equals: 3.
	self assert: (self markedTextOf: pane) equals: '{{ 1 / zero }}'
]

{ #category : 'tests' }
JinjaInspectorTest >> testErrorAtTheEnd [

	| error |
	error := self errorOf: 'one' , String lf , '{{ 1 / zero }}' with: { ('zero' -> 0) } asDictionary.
	self assert: (self markedTextOf: (error inspectionTemplate: self builder)) equals: '{{ 1 / zero }}'
]

{ #category : 'tests' }
JinjaInspectorTest >> testErrorWithoutTemplate [

	self deny: (self isActive: #inspectionTemplateContext: of: JinjaError new)
]

{ #category : 'tests' }
JinjaInspectorTest >> testNeeds [

	| template |
	template := environment templateFromString: '{% include page %}{{ a | upper }}{{ range(3) }}{{ a is odd }}'.
	self
		assert: (self rowsOf: (template inspectionNeeds: self builder))
		equals: #( #( 'variable' 'a' ) #( 'variable' 'page' ) #( 'filter' 'upper' ) #( 'test' 'odd' ) #( 'function' 'range' )
			   #( 'template' '(known when it runs)' ) )
]

{ #category : 'tests' }
JinjaInspectorTest >> testParts [

	| pane roots |
	pane := (environment templateFromString: 'a{% if b %}{{ c }}{% endif %}') inspectionParts: self builder.
	roots := pane roots.
	self
		assert: (roots collect: [ :each | pane columns asArray collect: [ :column | column readObject: each ] ]) asArray
		equals: #( #( 'Output' '1' 'a{% if b %}{{ c }}{% endif %}' ) #( 'If' '1' 'if b %}{{ c }}{% endif %}' ) ).
	self assert: ((pane children value: roots last) collect: [ :each | each class ]) equals: {
			JinjaNameNode.
			JinjaOutputNode }
]

{ #category : 'tests' }
JinjaInspectorTest >> testRunInTheDebugger [
	"An error that stops in the debugger finds these objects on the stack."

	| panes |
	panes := OrderedCollection new.
	environment globalAt: 'stop' put: (JinjaFunction withContext: [ :context |
				 self assert: (self isActive: #inspectionTemplateContext: of: context run).
				 panes add: (context run inspectionTemplate: self builder).
				 panes add: (context inspectionVariables: self builder).
				 '' ]).
	self assert: 'one' , String lf , '{{ stop() }}' with: { ('a' -> 1) } asDictionary renders: 'one' , String lf.
	self assert: (self markedTextOf: panes first) equals: '{{ stop() }}'.
	self assert: (self rowsOf: panes last) equals: #( #( 'a' '1' ) )
]

{ #category : 'tests' }
JinjaInspectorTest >> testSource [

	| pane |
	pane := (environment templateFromString: 'Hello {{ name }}') inspectionSource: self builder.
	self assert: pane text equals: 'Hello {{ name }}'.
	self deny: pane isEditable
]
