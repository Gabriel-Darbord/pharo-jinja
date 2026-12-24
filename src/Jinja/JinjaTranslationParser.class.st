"
I read a `trans` tag for JinjaTranslations, and answer the nodes that call `gettext` or one of its relatives.

The `count` is the node of the number that decides between the singular and the plural. It is the first variable, or the one that `pluralize` names.
"
Class {
	#name : 'JinjaTranslationParser',
	#superclass : 'Object',
	#instVars : [
		'parser',
		'start',
		'messageContext',
		'variables',
		'trims',
		'count',
		'countName',
		'assignment',
		'references',
		'usesNewStyle'
	],
	#category : 'Jinja-Extensions',
	#package : 'Jinja',
	#tag : 'Extensions'
}

{ #category : 'instance creation' }
JinjaTranslationParser class >> on: aParser [

	^ self new setParser: aParser
]

{ #category : 'nodes' }
JinjaTranslationParser >> callFor: singular plural: pluralOrNil [
	"The number is also one of the variables. Nodes change when they are bound, so that each place needs its own."

	| name arguments |
	name := 'gettext'.
	arguments := OrderedCollection new.
	messageContext ifNotNil: [
			arguments add: (self constant: messageContext).
			name := 'p' , name ].
	arguments add: (self constant: singular).
	pluralOrNil ifNotNil: [
			arguments
				add: (self constant: pluralOrNil);
				add: count deepCopy.
			name := 'n' , name ].
	^ (JinjaCallNode at: start)
		  node: (self nodeFor: name);
		  arguments: arguments asArray;
		  keywords: #(  );
		  yourself
]

{ #category : 'parsing' }
JinjaTranslationParser >> checkEnd: aBoolean [
	"The argument says whether the text can be followed by its plural."

	| name |
	(parser current isName: 'endtrans') ifTrue: [ ^ self ].
	(parser current isName: 'pluralize') ifTrue: [
			aBoolean ifTrue: [ ^ self ].
			parser error: 'a translatable section can have only one pluralize section' ].
	(parser current isName: 'trans') ifTrue: [ parser error: 'trans blocks can''t be nested; did you mean `endtrans`?' ].
	name := (parser current is: #name)
		        ifTrue: [ parser current value ]
		        ifFalse: [ 'None' ].
	parser error: ('control structures in translatable sections are not allowed; saw `{1}`' format: { name })
]

{ #category : 'nodes' }
JinjaTranslationParser >> constant: aString [

	^ (JinjaConstantNode at: start) value: aString
]

{ #category : 'parsing' }
JinjaTranslationParser >> countBy: aString with: aNode [
	"The variable decides between the singular and the plural. A call is only made once: its result gets a name."

	countName := aString.
	aNode isCall ifFalse: [ ^ count := aNode ].
	count := self nodeFor: '_trans'.
	assignment := (JinjaAssignNode at: start)
		              target: ((self nodeFor: '_trans') mode: #store);
		              node: aNode;
		              yourself.
	variables at: aString put: count
]

{ #category : 'nodes' }
JinjaTranslationParser >> finish: aString [

	| text |
	text := aString.
	trims ifTrue: [
		text := ' ' join:
			        ((JinjaText strip: text) lines collect: [ :each | JinjaText strip: each ] thenReject: [ :each | each isEmpty ]) ].
	^ (references isEmpty and: [ usesNewStyle not ])
		  ifTrue: [ text copyReplaceAll: '%%' with: '%' ]
		  ifFalse: [ text ]
]

{ #category : 'nodes' }
JinjaTranslationParser >> formatOf: aNode [

	^ (JinjaOperationNode at: start)
		  operator: #%;
		  left: aNode;
		  right: ((JinjaDictNode at: start)
				   keys: (variables keys asArray collect: [ :each | self constant: each ]);
				   values: variables values asArray;
				   yourself);
		  yourself
]

{ #category : 'nodes' }
JinjaTranslationParser >> keywords [
	"The function already gets the number that decides, and calls it `num` itself."

	^ variables associations asArray reject: [ :each | count isNotNil and: [ each key = 'num' and: [ countName = 'num' ] ] ]
]

{ #category : 'nodes' }
JinjaTranslationParser >> nodeFor: aString [

	^ (JinjaNameNode at: start)
		  name: aString;
		  mode: #load;
		  yourself
]

{ #category : 'nodes' }
JinjaTranslationParser >> nodesFor: singular plural: pluralOrNil [

	| call |
	call := self callFor: singular plural: pluralOrNil.
	usesNewStyle
		ifTrue: [ call keywords: self keywords ]
		ifFalse: [
				call := (JinjaMarkSafeWhenEscapingNode at: start) node: call.
				variables ifNotEmpty: [ call := self formatOf: call ] ].
	call := (JinjaOutputNode at: start) nodes: { call }.
	^ assignment ifNil: [ { call } ] ifNotNil: [
			  {
				  assignment.
				  call } ]
]

{ #category : 'parsing' }
JinjaTranslationParser >> parse [

	| singular plural |
	start := parser advance.
	(parser current is: #string) ifTrue: [ messageContext := parser advance value ].
	self parseVariables.
	singular := self parseTextWithPlural: true.
	(count isNil and: [ references isNotEmpty ]) ifTrue: [ self countBy: references first with: (self nodeFor: references first) ].
	(parser skipName: 'pluralize')
		ifTrue: [ plural := self parsePlural ]
		ifFalse: [ count := nil ].
	parser advance.
	references do: [ :each | variables at: each ifAbsentPut: [ self nodeFor: each ] ].
	(plural isNotNil and: [ count isNil ]) ifTrue: [ parser error: 'pluralize without variables' line: start lineNumber ].
	^ self nodesFor: (self finish: singular) plural: (plural ifNotNil: [ self finish: plural ])
]

{ #category : 'parsing' }
JinjaTranslationParser >> parsePlural [

	(parser current is: #blockEnd) ifFalse: [
			| token |
			token := parser expect: #name.
			countName := token value.
			count := variables at: countName ifAbsent: [
					         parser
						         error: ('unknown variable {1} for pluralization' format: { (JinjaText quote: token value) })
						         line: token lineNumber
						         class: JinjaAssertionError ] ].
	parser expect: #blockEnd.
	^ self parseTextWithPlural: false
]

{ #category : 'parsing' }
JinjaTranslationParser >> parseReferenceOn: aStream [

	| name |
	parser expect: #variableBegin.
	name := (parser expect: #name) value.
	references add: name.
	aStream
		nextPutAll: '%(';
		nextPutAll: name;
		nextPutAll: ')s'.
	parser expect: #variableEnd
]

{ #category : 'parsing' }
JinjaTranslationParser >> parseTextWithPlural: aBoolean [
	"Answer the text, with `%(name)s` for each variable. The name of the tag that ends it is the current token."

	^ String streamContents: [ :stream |
			  [ parser current is: #blockBegin ] whileFalse: [
					  parser current isEnd ifTrue: [ parser error: 'unclosed translation block' ].
					  (parser current is: #data)
						  ifTrue: [ stream nextPutAll: (parser advance value copyReplaceAll: '%' with: '%%') ]
						  ifFalse: [ self parseReferenceOn: stream ] ].
			  parser advance.
			  self checkEnd: aBoolean ]
]

{ #category : 'parsing' }
JinjaTranslationParser >> parseVariable: aString [

	| node |
	node := (parser skip: #=)
		        ifTrue: [ parser parseExpression ]
		        ifFalse: [ self nodeFor: aString ].
	variables at: aString put: node.
	count ifNil: [ self countBy: aString with: node ]
]

{ #category : 'parsing' }
JinjaTranslationParser >> parseVariables [
	"Read `count=users|length, name trimmed`, up to the end of the tag."

	| hasTrims |
	hasTrims := false.
	[ parser current is: #blockEnd ] whileFalse: [
			| token |
			variables ifNotEmpty: [ parser expect: #, ].
			(parser skip: #':') ifTrue: [ ^ parser expect: #blockEnd ].
			token := parser expect: #name.
			(variables includesKey: token value) ifTrue: [
					parser
						error: ('translatable variable {1} defined twice.' format: { (JinjaText quote: token value) })
						line: token lineNumber
						class: JinjaAssertionError ].
			(hasTrims not and: [ (#( 'trimmed' 'notrimmed' ) includes: token value) and: [ (parser current is: #=) not ] ])
				ifTrue: [
						hasTrims := true.
						trims := token value = 'trimmed' ]
				ifFalse: [ self parseVariable: token value ] ].
	parser advance
]

{ #category : 'initialization' }
JinjaTranslationParser >> setParser: aParser [

	parser := aParser.
	variables := OrderedDictionary new.
	references := OrderedCollection new.
	usesNewStyle := trims := false
]

{ #category : 'accessing' }
JinjaTranslationParser >> trims: aBoolean [

	trims := aBoolean
]

{ #category : 'accessing' }
JinjaTranslationParser >> usesNewStyle: aBoolean [

	usesNewStyle := aBoolean
]
