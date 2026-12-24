"
I read a template and answer the tree of its nodes. I follow the parser of Jinja 3.1.6, and signal a JinjaSyntaxError that says what I expected and what I found.

```smalltalk
(JinjaParser on: 'Hello {{ name }}!') parse class. ""JinjaTemplateNode""
(JinjaParser on: '1 + 2') parseLoneExpression class. ""JinjaOperationNode""
```

`tags:` gives me the tags of extensions: a dictionary from the name of a tag to the JinjaExtension that reads it.
"
Class {
	#name : 'JinjaParser',
	#superclass : 'Object',
	#instVars : [
		'lexer',
		'templateName',
		'tags',
		'current',
		'following',
		'openTags',
		'expectedTags',
		'depth'
	],
	#classVars : [
		'Statements'
	],
	#category : 'Jinja-Reading',
	#package : 'Jinja',
	#tag : 'Reading'
}

{ #category : 'accessing' }
JinjaParser class >> maximumDepth [
	"Answer how deep parentheses and blocks may nest. Python has a limit that is close to it."

	^ 200
]

{ #category : 'instance creation' }
JinjaParser class >> on: aString [

	^ self on: aString syntax: JinjaSyntax new name: nil
]

{ #category : 'instance creation' }
JinjaParser class >> on: aString syntax: aSyntax name: aNameOrNil [

	^ self new setLexer: (JinjaLexer on: aString syntax: aSyntax name: aNameOrNil) name: aNameOrNil
]

{ #category : 'accessing' }
JinjaParser class >> statements [
	"Answer the messages that read the tags of Jinja itself, by name."

	^ Statements ifNil: [
			  Statements := Dictionary newFromPairs:
				                #( 'for' #parseFor 'if' #parseIf 'block' #parseBlock 'extends' #parseExtends 'print' #parsePrint 'macro'
				                   #parseMacro 'include' #parseInclude 'from' #parseFrom 'import' #parseImport 'set' #parseSet 'with' #parseWith
				                   'autoescape' #parseAutoescape 'call' #parseCallBlock 'filter' #parseFilterBlock ) ]
]

{ #category : 'tokens' }
JinjaParser >> advance [
	"Go to the next token, and answer the one that I leave."

	| token |
	token := current.
	current := following ifNil: [ lexer next ].
	following := nil.
	^ token
]

{ #category : 'targets' }
JinjaParser >> checkTarget: aNode [

	aNode isAssignable ifFalse: [ self error: 'can''t assign to ' , (JinjaText quote: aNode kindName) line: aNode lineNumber ]
]

{ #category : 'tokens' }
JinjaParser >> current [

	^ current
]

{ #category : 'postfixes' }
JinjaParser >> ensure: aBoolean at: aToken [

	aBoolean ifFalse: [ self error: 'invalid syntax for function call expression' line: aToken lineNumber ]
]

{ #category : 'error handling' }
JinjaParser >> error: aString [

	self error: aString line: current lineNumber
]

{ #category : 'errors' }
JinjaParser >> error: aString line: anInteger [

	self error: aString line: anInteger class: JinjaSyntaxError
]

{ #category : 'errors' }
JinjaParser >> error: aString line: anInteger class: anErrorClass [

	anErrorClass
		signal: aString
		line: anInteger
		template: templateName
		source: lexer source
]

{ #category : 'errors' }
JinjaParser >> errorExpected: aString [

	| expected |
	expected := JinjaText quote: aString.
	current isEnd ifTrue: [
		^ self error: (String streamContents: [ :stream | stream << 'unexpected end of template, expected ' << expected << '.' ]) ].
	self error: ('expected token {1}, got {2}' format: {
				 expected.
				 (JinjaText quote: current text) })
]

{ #category : 'errors' }
JinjaParser >> errorTag: aNameOrNil line: anInteger [
	"Say which tag is wrong, and which one is needed to go on."

	self
		error: (String streamContents: [ :stream |
					 aNameOrNil ifNil: [ stream nextPutAll: 'Unexpected end of template.' ] ifNotNil: [
							 stream
								 nextPutAll: 'Encountered unknown tag ';
								 nextPutAll: (JinjaText quote: aNameOrNil);
								 nextPut: $. ].
					 self printExpectedTagsFor: aNameOrNil on: stream.
					 openTags ifNotEmpty: [
							 stream
								 nextPutAll: ' The innermost block that needs to be closed is ';
								 nextPutAll: (JinjaText quote: openTags last);
								 nextPut: $. ] ])
		line: anInteger
]

{ #category : 'errors' }
JinjaParser >> errorUnknownTag: aToken [

	self errorTag: aToken value line: aToken lineNumber
]

{ #category : 'tokens' }
JinjaParser >> expect: aSymbol [
	"Answer the current token, which must have this type, and go to the next one."

	(current is: aSymbol) ifFalse: [ self errorExpected: (JinjaToken describe: aSymbol) ].
	^ self advance
]

{ #category : 'tokens' }
JinjaParser >> expectName: aString [

	(current isName: aString) ifFalse: [ self errorExpected: aString ].
	^ self advance
]

{ #category : 'parsing' }
JinjaParser >> flush: output to: body [

	output ifEmpty: [ ^ self ].
	body add: ((JinjaOutputNode at: output first) nodes: output asArray).
	output removeAll
]

{ #category : 'tokens' }
JinjaParser >> following [
	"Answer the token after the current one, and stay where I am."

	^ following ifNil: [ following := lexer next ]
]

{ #category : 'expressions' }
JinjaParser >> isTupleEnd [

	^ #( #variableEnd #blockEnd #')' ) includes: current type
]

{ #category : 'parsing' }
JinjaParser >> nested: aBlock [
	"Evaluate the block, one level deeper."

	| result |
	depth := depth + 1.
	depth > self class maximumDepth ifTrue: [ self error: 'too many nested parts' line: current lineNumber class: JinjaSyntaxError ].
	result := aBlock value.
	depth := depth - 1.
	^ result
]

{ #category : 'parsing' }
JinjaParser >> parse [
	"Answer the JinjaTemplateNode of the whole template."

	| node |
	current := lexer next.
	node := JinjaTemplateNode at: current.
	node lineNumber: 1.
	^ node body: (self parseUntil: nil)
]

{ #category : 'expressions' }
JinjaParser >> parse: operators between: aBlock [
	"Read operands with the block, and join them from left to right."

	| token node |
	token := current.
	node := aBlock value.
	[ operators includes: current type ] whileTrue: [
			node := (JinjaOperationNode at: token)
				        operator: self advance type;
				        left: node;
				        right: aBlock value;
				        yourself ].
	^ node
]

{ #category : 'expressions' }
JinjaParser >> parseAnd [

	| token node |
	token := current.
	node := self parseNot.
	[ self skipName: 'and' ] whileTrue: [
			node := (JinjaAndNode at: token)
				        left: node;
				        right: self parseNot;
				        yourself ].
	^ node
]

{ #category : 'postfixes' }
JinjaParser >> parseArgumentOf: aNode at: aToken arguments: arguments keywords: keywords [

	(self skip: #*) ifTrue: [
			self ensure: aNode moreArguments isNil & aNode moreKeywords isNil at: aToken.
			^ aNode moreArguments: self parseExpression ].
	(self skip: #'**') ifTrue: [
			self ensure: aNode moreKeywords isNil at: aToken.
			^ aNode moreKeywords: self parseExpression ].
	((current is: #name) and: [ self following is: #= ]) ifTrue: [
			| name |
			self ensure: aNode moreKeywords isNil at: aToken.
			name := self advance value.
			self advance.
			^ keywords add: name -> self parseExpression ].
	self ensure: aNode moreArguments isNil & aNode moreKeywords isNil & keywords isEmpty at: aToken.
	arguments add: self parseExpression
]

{ #category : 'postfixes' }
JinjaParser >> parseArgumentsOf: aNode [

	| token arguments keywords |
	token := self expect: #'('.
	arguments := OrderedCollection new.
	keywords := OrderedCollection new.
	self separatedUntil: #')' do: [
			self nested: [
					self
						parseArgumentOf: aNode
						at: token
						arguments: arguments
						keywords: keywords ] ].
	aNode
		arguments: arguments asArray;
		keywords: keywords asArray
]

{ #category : 'postfixes' }
JinjaParser >> parseAttributeOf: aNode [

	| token attribute |
	token := self advance.
	attribute := self advance.
	(attribute is: #name) ifTrue: [
			^ (JinjaAttributeNode at: token)
				  node: aNode;
				  attribute: attribute value;
				  yourself ].
	(attribute is: #integer) ifFalse: [ self error: 'expected name or number' line: attribute lineNumber ].
	^ (JinjaItemNode at: token)
		  node: aNode;
		  argument: ((JinjaConstantNode at: attribute) value: attribute value);
		  yourself
]

{ #category : 'statements' }
JinjaParser >> parseAutoescape [

	^ (JinjaAutoescapeNode at: self advance)
		  value: self parseExpression;
		  body: (self parseBodyTo: 'endautoescape');
		  yourself
]

{ #category : 'statements' }
JinjaParser >> parseBlock [

	| node |
	node := JinjaBlockNode at: self advance.
	node
		name: (self expect: #name) value;
		isScoped: (self skipName: 'scoped');
		isRequired: (self skipName: 'required').
	(current is: #-) ifTrue: [
		self error: 'Block names in Jinja have to be valid Python identifiers and may not contain hyphens, use an underscore instead.' ].
	node body: (self parseBodyTo: 'endblock').
	(node isRequired and: [ (node body allSatisfy: [ :each | each isBlank ]) not ]) ifTrue: [
		self error: 'Required blocks can only contain comments or whitespace' ].
	self skipName: node name.
	^ node
]

{ #category : 'parsing' }
JinjaParser >> parseBodyTo: endTag [
	"Answer the nodes up to the tag, and go over its name."

	| body |
	body := self parseBodyUntil: { endTag }.
	self advance.
	^ body
]

{ #category : 'parsing' }
JinjaParser >> parseBodyUntil: endTags [
	"Answer the nodes between the end of the current tag and one of the given tags. The name of that tag is the current token."

	self skip: #':'.
	self expect: #blockEnd.
	^ self nested: [ self parseUntil: endTags ]
]

{ #category : 'statements' }
JinjaParser >> parseCallBlock [

	| node |
	node := JinjaCallBlockNode at: self advance.
	node
		arguments: #(  );
		defaults: #(  ).
	(current is: #'(') ifTrue: [ self parseSignatureOf: node ].
	node call: self parseExpression.
	node call isCall ifFalse: [ self error: 'expected call' line: node lineNumber ].
	^ node body: (self parseBodyTo: 'endcall')
]

{ #category : 'postfixes' }
JinjaParser >> parseCallOf: aNode [

	| node |
	node := (JinjaCallNode at: current) node: aNode.
	self parseArgumentsOf: node.
	^ node
]

{ #category : 'expressions' }
JinjaParser >> parseComparison [

	| token node operators operands operator |
	token := current.
	node := self parseSum.
	operators := OrderedCollection new.
	operands := OrderedCollection new.
	[ (operator := self parseComparisonOperator) isNil ] whileFalse: [
			operators add: operator.
			operands add: self parseSum ].
	operators ifEmpty: [ ^ node ].
	^ (JinjaComparisonNode at: token)
		  node: node;
		  operators: operators asArray;
		  operands: operands asArray;
		  yourself
]

{ #category : 'expressions' }
JinjaParser >> parseComparisonOperator [
	"Go over an operator that compares and answer it, or answer nil when there is none."

	(#( #'==' #'!=' #< #'<=' #> #'>=' ) includes: current type) ifTrue: [ ^ self advance type ].
	(self skipName: 'in') ifTrue: [ ^ #in ].
	((current isName: 'not') and: [ self following isName: 'in' ]) ifFalse: [ ^ nil ].
	self advance.
	self advance.
	^ #notIn
]

{ #category : 'expressions' }
JinjaParser >> parseConcatenation [

	| token nodes |
	token := current.
	nodes := OrderedCollection with: self parseProduct.
	[ self skip: #~ ] whileTrue: [ nodes add: self parseProduct ].
	nodes size = 1 ifTrue: [ ^ nodes first ].
	^ (JinjaConcatenationNode at: token) nodes: nodes asArray
]

{ #category : 'statements' }
JinjaParser >> parseContextOr: aBoolean [
	"Read `with context` or `without context`, else answer the default."

	| with |
	((current isNameIn: #( 'with' 'without' )) and: [ self following isName: 'context' ]) ifFalse: [ ^ aBoolean ].
	with := self advance value = 'with'.
	self advance.
	^ with
]

{ #category : 'expressions' }
JinjaParser >> parseDictionary [

	| token keys values |
	token := self advance.
	keys := OrderedCollection new.
	values := OrderedCollection new.
	self separatedUntil: #'}' do: [
			keys add: self parseExpression.
			self expect: #':'.
			values add: self parseExpression ].
	^ (JinjaDictNode at: token)
		  keys: keys asArray;
		  values: values asArray;
		  yourself
]

{ #category : 'postfixes' }
JinjaParser >> parseDottedName [

	^ String streamContents: [ :stream |
			  stream nextPutAll: (self expect: #name) value.
			  [ self skip: #'.' ] whileTrue: [
					  stream
						  nextPut: $.;
						  nextPutAll: (self expect: #name) value ] ]
]

{ #category : 'expressions' }
JinjaParser >> parseExpression [
	"Read `a if b else c`, or anything that binds stronger."

	| token node |
	token := current.
	node := self parseOr.
	[ self skipName: 'if' ] whileTrue: [
			node := (JinjaConditionalNode at: token)
				        consequence: node;
				        test: self parseOr;
				        alternative: ((self skipName: 'else') ifTrue: [ self nested: [ self parseExpression ] ]);
				        yourself ].
	^ node
]

{ #category : 'statements' }
JinjaParser >> parseExtends [

	^ (JinjaExtendsNode at: self advance) template: self parseExpression
]

{ #category : 'statements' }
JinjaParser >> parseFilterBlock [

	| node |
	node := JinjaFilterBlockNode at: self advance.
	node filter: (self parseFiltersOf: (self parseFilterOf: nil)).
	^ node body: (self parseBodyTo: 'endfilter')
]

{ #category : 'postfixes' }
JinjaParser >> parseFilterExpressionOf: aNode [

	| node |
	node := aNode.
	[ true ] whileTrue: [
			(current is: #|)
				ifTrue: [ node := self parseFiltersOf: node ]
				ifFalse: [
						(current isName: 'is')
							ifTrue: [ node := self parseTestOf: node ]
							ifFalse: [
									(current is: #'(') ifFalse: [ ^ node ].
									node := self parseCallOf: node ] ] ]
]

{ #category : 'postfixes' }
JinjaParser >> parseFilterOf: aNodeOrNil [

	| node |
	node := (JinjaFilterNode at: current)
		        node: aNodeOrNil;
		        name: self parseDottedName;
		        arguments: #(  );
		        keywords: #(  );
		        yourself.
	(current is: #'(') ifTrue: [ self parseArgumentsOf: node ].
	^ node
]

{ #category : 'postfixes' }
JinjaParser >> parseFiltersOf: aNodeOrNil [

	| node |
	node := aNodeOrNil.
	[ self skip: #| ] whileTrue: [ node := self parseFilterOf: node ].
	^ node
]

{ #category : 'statements' }
JinjaParser >> parseFor [

	| node |
	node := JinjaForNode at: self advance.
	node target: (self parseTarget: false).
	self expectName: 'in'.
	node iterable: (self parseTupleOf: [ self parseOr ] parenthesized: false).
	(self skipName: 'if') ifTrue: [ node test: self parseExpression ].
	node isRecursive: (self skipName: 'recursive').
	node body: (self parseBodyUntil: #( 'endfor' 'else' )).
	node otherwise: (self advance value = 'else'
			 ifTrue: [ self parseBodyTo: 'endfor' ]
			 ifFalse: [ #(  ) ]).
	^ node
]

{ #category : 'statements' }
JinjaParser >> parseFrom [

	| node names context |
	node := JinjaFromImportNode at: self advance.
	node template: self parseExpression.
	self expectName: 'import'.
	names := OrderedCollection new.
	[
		names ifNotEmpty: [ self expect: #, ].
		(current is: #name) ifFalse: [ self expect: #name ].
		context := self parseContextOr: nil.
		context isNil and: [
				names add: self parseImportedName.
				context := self parseContextOr: nil.
				context isNil and: [ current is: #, ] ] ] whileTrue.
	^ node
		  names: names asArray;
		  withContext: context = true;
		  yourself
]

{ #category : 'statements' }
JinjaParser >> parseIf [

	| result node alternatives |
	result := node := JinjaIfNode at: self advance.
	alternatives := OrderedCollection new.
	result otherwise: #(  ).
	[
		| tag |
		node test: (self parseTupleOf: [ self parseOr ] parenthesized: false).
		node body: (self parseBodyUntil: #( 'elif' 'else' 'endif' )).
		tag := self advance value.
		tag = 'else' ifTrue: [ result otherwise: (self parseBodyTo: 'endif') ].
		tag = 'elif' ] whileTrue: [
			node := JinjaIfNode at: current.
			node
				alternatives: #(  );
				otherwise: #(  ).
			alternatives add: node ].
	^ result alternatives: alternatives asArray
]

{ #category : 'statements' }
JinjaParser >> parseImport [

	| node |
	node := JinjaImportNode at: self advance.
	node template: self parseExpression.
	self expectName: 'as'.
	node target: (self parseTargetName: #store).
	^ node withContext: (self parseContextOr: false)
]

{ #category : 'statements' }
JinjaParser >> parseImportedName [
	"Answer an association from the name in the other template to the node that names it here."

	| name |
	name := self parseTargetName: #store.
	(name name beginsWith: '_') ifTrue: [
		self error: 'names starting with an underline can not be imported' line: name lineNumber class: JinjaAssertionError ].
	^ name name -> ((self skipName: 'as')
		   ifTrue: [ self parseTargetName: #store ]
		   ifFalse: [ name ])
]

{ #category : 'statements' }
JinjaParser >> parseInclude [

	| node |
	node := JinjaIncludeNode at: self advance.
	node template: self parseExpression.
	node ignoresMissing: ((current isName: 'ignore') and: [ self following isName: 'missing' ]).
	node ignoresMissing ifTrue: [
			self advance.
			self advance ].
	^ node withContext: (self parseContextOr: true)
]

{ #category : 'postfixes' }
JinjaParser >> parseItemOf: aNode [

	| token arguments |
	token := self advance.
	arguments := OrderedCollection new.
	[ current is: #']' ] whileFalse: [
			arguments ifNotEmpty: [ self expect: #, ].
			arguments add: (self nested: [ self parseSubscript ]) ].
	self advance.
	arguments size = 1 ifTrue: [ ^ arguments first subscriptOf: aNode at: token ].
	(arguments anySatisfy: [ :each | each isSlice ]) ifTrue: [
		self error: 'a slice can not be a part of a tuple' line: token lineNumber ].
	^ ((JinjaTupleNode at: token) items: arguments asArray) subscriptOf: aNode at: token
]

{ #category : 'expressions' }
JinjaParser >> parseList [

	| token items |
	token := self advance.
	items := OrderedCollection new.
	self separatedUntil: #']' do: [ items add: self parseExpression ].
	^ (JinjaListNode at: token) items: items asArray
]

{ #category : 'parsing' }
JinjaParser >> parseLoneExpression [
	"Answer the node of an expression that has no marks around it."

	| node |
	lexer startInExpression.
	current := lexer next.
	node := self parseExpression.
	current isEnd ifFalse: [ self error: 'chunk after expression' ].
	^ node
]

{ #category : 'statements' }
JinjaParser >> parseMacro [

	| node |
	node := JinjaMacroNode at: self advance.
	node name: (self parseTargetName: #store) name.
	self parseSignatureOf: node.
	^ node body: (self parseBodyTo: 'endmacro')
]

{ #category : 'expressions' }
JinjaParser >> parseNameWithNamespace: aBoolean [

	| token name |
	token := self advance.
	name := token value.
	(#( 'true' 'True' ) includes: name) ifTrue: [ ^ (JinjaConstantNode at: token) value: true ].
	(#( 'false' 'False' ) includes: name) ifTrue: [ ^ (JinjaConstantNode at: token) value: false ].
	(#( 'none' 'None' ) includes: name) ifTrue: [ ^ JinjaConstantNode at: token ].
	(aBoolean and: [ self skip: #'.' ]) ifTrue: [
			^ (JinjaNamespaceNode at: token)
				  name: name;
				  attribute: (self expect: #name) value;
				  yourself ].
	^ (JinjaNameNode at: token)
		  name: name;
		  mode: #load;
		  yourself
]

{ #category : 'expressions' }
JinjaParser >> parseNot [

	| token |
	token := current.
	^ (self skipName: 'not')
		  ifTrue: [ (JinjaNotNode at: token) node: (self nested: [ self parseNot ]) ]
		  ifFalse: [ self parseComparison ]
]

{ #category : 'expressions' }
JinjaParser >> parseOr [

	| token node |
	token := current.
	node := self parseAnd.
	[ self skipName: 'or' ] whileTrue: [
			node := (JinjaOrNode at: token)
				        left: node;
				        right: self parseAnd;
				        yourself ].
	^ node
]

{ #category : 'postfixes' }
JinjaParser >> parsePostfixesOf: aNode [

	| node |
	node := aNode.
	[ true ] whileTrue: [
			(current is: #'.')
				ifTrue: [ node := self parseAttributeOf: node ]
				ifFalse: [
						(current is: #'[')
							ifTrue: [ node := self parseItemOf: node ]
							ifFalse: [
									(current is: #'(') ifFalse: [ ^ node ].
									node := self parseCallOf: node ] ] ]
]

{ #category : 'expressions' }
JinjaParser >> parsePower [

	^ self parse: #( #'**' ) between: [ self parseUnary: true ]
]

{ #category : 'expressions' }
JinjaParser >> parsePrimaryWithNamespace: aBoolean [

	(current is: #name) ifTrue: [ ^ self parseNameWithNamespace: aBoolean ].
	(current is: #string) ifTrue: [ ^ self parseStrings ].
	((current is: #integer) or: [ current is: #float ]) ifTrue: [ ^ (JinjaConstantNode at: current) value: self advance value ].
	(current is: #'(') ifTrue: [
			| node |
			self advance.
			node := self nested: [ self parseTupleOf: [ self parseExpression ] parenthesized: true ].
			self expect: #')'.
			^ node ].
	(current is: #'[') ifTrue: [ ^ self nested: [ self parseList ] ].
	(current is: #'{') ifTrue: [ ^ self nested: [ self parseDictionary ] ].
	self error: 'unexpected ' , (JinjaText quote: current text)
]

{ #category : 'statements' }
JinjaParser >> parsePrint [

	| node nodes |
	node := JinjaOutputNode at: self advance.
	nodes := OrderedCollection new.
	[ current is: #blockEnd ] whileFalse: [
			nodes ifNotEmpty: [ self expect: #, ].
			nodes add: self parseExpression ].
	^ node nodes: nodes asArray
]

{ #category : 'expressions' }
JinjaParser >> parseProduct [

	^ self parse: #( #* #/ #'//' #% ) between: [ self parsePower ]
]

{ #category : 'statements' }
JinjaParser >> parseSet [

	| token target |
	token := self advance.
	target := self parseTarget: true.
	(self skip: #=) ifTrue: [
			^ (JinjaAssignNode at: token)
				  target: target;
				  node: self parseTuple;
				  yourself ].
	^ (JinjaAssignBlockNode at: token)
		  target: target;
		  filter: (self parseFiltersOf: nil);
		  body: (self parseBodyTo: 'endset');
		  yourself
]

{ #category : 'statements' }
JinjaParser >> parseSignatureOf: aNode [

	| arguments defaults |
	arguments := OrderedCollection new.
	defaults := OrderedCollection new.
	self expect: #'('.
	[ current is: #')' ] whileFalse: [
			| argument |
			arguments ifNotEmpty: [ self expect: #, ].
			argument := self parseTargetName: #param.
			(self skip: #=)
				ifTrue: [ defaults add: self parseExpression ]
				ifFalse: [ defaults ifNotEmpty: [ self error: 'non-default argument follows default argument' ] ].
			arguments add: argument ].
	self advance.
	aNode
		arguments: arguments asArray;
		defaults: defaults asArray
]

{ #category : 'postfixes' }
JinjaParser >> parseSliceBound [

	^ ((current is: #']') or: [ current is: #, ]) ifFalse: [ self parseExpression ]
]

{ #category : 'statements' }
JinjaParser >> parseStatement [
	"Answer the nodes that the tag stands for."

	| token statement nodes |
	token := current.
	(token is: #name) ifFalse: [ self error: 'tag name expected' ].
	statement := self class statements at: token value ifAbsent: [ nil ].
	(statement isNil and: [ (tags includesKey: token value) not ]) ifTrue: [ ^ self errorUnknownTag: token ].
	openTags addLast: token value.
	nodes := statement ifNil: [ (tags at: token value) parse: self ] ifNotNil: [ self perform: statement ].
	openTags removeLast.
	^ nodes isCollection
		  ifTrue: [ nodes ]
		  ifFalse: [ { nodes } ]
]

{ #category : 'expressions' }
JinjaParser >> parseStrings [
	"Strings that follow each other are one."

	| token text |
	token := self advance.
	text := token value.
	[ current is: #string ] whileTrue: [ text := text , self advance value ].
	^ (JinjaConstantNode at: token) value: text
]

{ #category : 'postfixes' }
JinjaParser >> parseSubscript [
	"Read an index or key, or a slice such as `1:-1`."

	| token start stop step |
	token := current.
	(current is: #':') ifFalse: [
			start := self parseExpression.
			(current is: #':') ifFalse: [ ^ start ] ].
	self advance.
	(current is: #':') ifFalse: [ stop := self parseSliceBound ].
	(self skip: #':') ifTrue: [ step := self parseSliceBound ].
	^ (JinjaSliceNode at: token)
		  start: start;
		  stop: stop;
		  step: step;
		  yourself
]

{ #category : 'expressions' }
JinjaParser >> parseSum [

	^ self parse: #( #+ #- ) between: [ self parseConcatenation ]
]

{ #category : 'targets' }
JinjaParser >> parseTarget: aBoolean [
	"Answer the node of what is set: a name, several names, or, when the argument is true, a value of a namespace."

	| target |
	target := self parseTupleOf: [ self parsePrimaryWithNamespace: aBoolean ] parenthesized: false.
	self checkTarget: target.
	^ target mode: #store
]

{ #category : 'targets' }
JinjaParser >> parseTargetName: aMode [

	| node |
	node := (JinjaNameNode at: current)
		        name: (self expect: #name) value;
		        mode: aMode;
		        yourself.
	self checkTarget: node.
	^ node
]

{ #category : 'postfixes' }
JinjaParser >> parseTestOf: aNode [

	| token isNegated node |
	token := self advance.
	isNegated := self skipName: 'not'.
	node := (JinjaTestNode at: token)
		        node: aNode;
		        name: self parseDottedName;
		        arguments: #(  );
		        keywords: #(  );
		        yourself.
	(current is: #'(')
		ifTrue: [ self parseArgumentsOf: node ]
		ifFalse: [
				self startsTestArgument ifTrue: [
						(current isName: 'is') ifTrue: [ self error: 'You cannot chain multiple tests with is' ].
						node arguments: { (self parsePostfixesOf: (self parsePrimaryWithNamespace: false)) } ] ].
	^ isNegated
		  ifTrue: [ (JinjaNotNode at: token) node: node ]
		  ifFalse: [ node ]
]

{ #category : 'expressions' }
JinjaParser >> parseTuple [

	^ self parseTupleOf: [ self parseExpression ] parenthesized: false
]

{ #category : 'expressions' }
JinjaParser >> parseTupleOf: aBlock parenthesized: aBoolean [
	"Read what the block reads, or several of them with commas between, which make a tuple."

	| token items isTuple hasMore |
	token := current.
	items := OrderedCollection new.
	isTuple := false.
	hasMore := true.
	[ hasMore and: [ self isTupleEnd not ] ] whileTrue: [
			items add: aBlock value.
			hasMore := self skip: #,.
			hasMore ifTrue: [ isTuple := true ] ].
	isTuple ifFalse: [
			items ifNotEmpty: [ ^ items first ].
			aBoolean ifFalse: [ self error: 'Expected an expression, got ' , (JinjaText quote: current text) ] ].
	^ (JinjaTupleNode at: token) items: items asArray
]

{ #category : 'expressions' }
JinjaParser >> parseUnary: withFilters [

	| token node |
	token := current.
	node := ((current is: #-) or: [ current is: #+ ])
		        ifTrue: [
				        (JinjaSignNode at: token)
					        operator: self advance type;
					        node: (self nested: [ self parseUnary: false ]);
					        yourself ]
		        ifFalse: [ self parsePrimaryWithNamespace: false ].
	node := self parsePostfixesOf: node.
	^ withFilters
		  ifTrue: [ self parseFilterExpressionOf: node ]
		  ifFalse: [ node ]
]

{ #category : 'parsing' }
JinjaParser >> parseUntil: endTags [
	"Answer the nodes up to one of the tags, which stays the current token, or up to the end when there are none."

	| body output |
	body := OrderedCollection new.
	output := OrderedCollection new.
	endTags ifNotNil: [ expectedTags addLast: endTags ].
	[ current isEnd ] whileFalse: [
			(current is: #data)
				ifTrue: [ output add: ((JinjaDataNode at: current) text: self advance value) ]
				ifFalse: [
						(current is: #variableBegin)
							ifTrue: [
									self advance.
									output add: self parseTuple.
									self expect: #variableEnd ]
							ifFalse: [
									self flush: output to: body.
									self expect: #blockBegin.
									(endTags isNotNil and: [ current isNameIn: endTags ]) ifTrue: [
											expectedTags removeLast.
											^ body asArray ].
									body addAll: self parseStatement.
									self expect: #blockEnd ] ] ].
	self flush: output to: body.
	endTags ifNotNil: [ self errorTag: nil line: current lineNumber ].
	^ body asArray
]

{ #category : 'statements' }
JinjaParser >> parseWith [

	| node targets values |
	node := JinjaWithNode at: self advance.
	targets := OrderedCollection new.
	values := OrderedCollection new.
	[ current is: #blockEnd ] whileFalse: [
			targets ifNotEmpty: [ self expect: #, ].
			targets add: ((self parseTarget: false) mode: #param).
			self expect: #=.
			values add: self parseExpression ].
	^ node
		  targets: targets asArray;
		  values: values asArray;
		  body: (self parseBodyTo: 'endwith');
		  yourself
]

{ #category : 'errors' }
JinjaParser >> printExpectedTagsFor: aNameOrNil on: aStream [

	| looking |
	expectedTags ifEmpty: [ ^ self ].
	looking := ' or ' join: (expectedTags last collect: [ :each | JinjaText quote: each ]).
	aStream nextPutAll: ((expectedTags anySatisfy: [ :each | each includes: aNameOrNil ])
			 ifTrue: [ ' You probably made a nesting mistake. Jinja is expecting this tag, but currently looking for ' ]
			 ifFalse: [ ' Jinja was looking for the following tags: ' ]).
	aStream
		nextPutAll: looking;
		nextPut: $.
]

{ #category : 'expressions' }
JinjaParser >> separatedUntil: aSymbol do: aBlock [
	"Evaluate the block for each part between commas, and go over the bracket that ends them. A comma may come before it."

	| isFirst |
	isFirst := true.
	[ current is: aSymbol ] whileFalse: [
			isFirst ifFalse: [ self expect: #, ].
			isFirst := false.
			(current is: aSymbol) ifFalse: [ aBlock value ] ].
	self advance
]

{ #category : 'initialization' }
JinjaParser >> setLexer: aLexer name: aNameOrNil [

	lexer := aLexer.
	templateName := aNameOrNil.
	tags := Dictionary new.
	openTags := OrderedCollection new.
	expectedTags := OrderedCollection new.
	depth := 0
]

{ #category : 'tokens' }
JinjaParser >> skip: aSymbol [
	"Go over the current token when it has this type, and answer whether it had."

	(current is: aSymbol) ifFalse: [ ^ false ].
	self advance.
	^ true
]

{ #category : 'tokens' }
JinjaParser >> skipName: aString [

	(current isName: aString) ifFalse: [ ^ false ].
	self advance.
	^ true
]

{ #category : 'accessing' }
JinjaParser >> source [

	^ lexer source
]

{ #category : 'postfixes' }
JinjaParser >> startsTestArgument [
	"A test may take its argument without parentheses, as in `x is divisibleby 3`."

	^ (#( #name #string #integer #float #'[' #'{' ) includes: current type) and: [ (current isNameIn: #( 'else' 'or' 'and' )) not ]
]

{ #category : 'accessing' }
JinjaParser >> tags: aDictionary [

	tags := aDictionary
]

{ #category : 'accessing' }
JinjaParser >> templateName [

	^ templateName
]
