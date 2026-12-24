"
I make the values and the environment of a JinjaCase from its JSON.

What JSON does not have is a dictionary with one key: `{""tuple"": [1, 2]}` or `{""float"": ""0.1""}`. The program gives its data as a user of the library does: a list is an Array and a dictionary an OrderedDictionary.
"
Class {
	#name : 'JinjaCaseReader',
	#superclass : 'Object',
	#instVars : [
		'environment'
	],
	#category : 'Jinja-Comparison',
	#package : 'Jinja-Comparison'
}

{ #category : 'accessing' }
JinjaCaseReader class >> extensions [

	^ Dictionary newFromPairs: {
			  'ExprStmtExtension'.
			  JinjaExpressionStatements.
			  'LoopControlExtension'.
			  JinjaLoopControls.
			  'DebugExtension'.
			  JinjaDebugging.
			  'InternationalizationExtension'.
			  JinjaTranslations }
]

{ #category : 'instance creation' }
JinjaCaseReader class >> forCase: aCase [

	^ self new
		  setEnvironment: (aCase fields at: 'environment') templates: (aCase fields at: 'templates');
		  readGlobals: (aCase fields at: 'globals' ifAbsent: [ nil ]);
		  yourself
]

{ #category : 'accessing' }
JinjaCaseReader class >> kinds [
	"Answer the message that makes a value of each kind."

	^ Dictionary newFromPairs:
		  #( 'int' #integer: 'float' #float: 'markup' #markup: 'tuple' #tuple: 'set' #set: 'dict' #dictionary: 'range' #range: 'iterator'
		     #iterator: 'function' #function: 'newstyle' #newStyle: )
]

{ #category : 'accessing' }
JinjaCaseReader class >> syntaxSettings [
	"Answer which message changes the part of the syntax that Python calls so."

	^ Dictionary newFromPairs:
		  #( 'block_start_string' #blockStart: 'block_end_string' #blockEnd: 'variable_start_string' #variableStart: 'variable_end_string'
		     #variableEnd: 'comment_start_string' #commentStart: 'comment_end_string' #commentEnd: 'line_statement_prefix'
		     #lineStatementPrefix: 'line_comment_prefix' #lineCommentPrefix: 'trim_blocks' #trimBlocks: 'lstrip_blocks' #lstripBlocks:
		     'newline_sequence' #newlineSequence: 'keep_trailing_newline' #keepTrailingNewline: )
]

{ #category : 'initialization' }
JinjaCaseReader >> addExtension: anExtension for: settings [

	(anExtension isKindOf: JinjaTranslations) ifTrue: [
			anExtension
				usesNewStyle: (settings at: 'newstyle_gettext' ifAbsent: [ false ]);
				trims: (settings at: 'trimmed' ifAbsent: [ false ]) ].
	environment addExtension: anExtension
]

{ #category : 'kinds' }
JinjaCaseReader >> dictionary: pairs [

	| dictionary |
	dictionary := OrderedDictionary new.
	pairs do: [ :each | dictionary at: (self valueOf: each first) put: (self valueOf: each second) ].
	^ dictionary
]

{ #category : 'accessing' }
JinjaCaseReader >> environment [

	^ environment
]

{ #category : 'values' }
JinjaCaseReader >> float: aString [

	aString = 'inf' ifTrue: [ ^ Float infinity ].
	aString = '-inf' ifTrue: [ ^ Float infinity negated ].
	^ aString = 'nan'
		  ifTrue: [ Float nan copy ]
		  ifFalse: [ (Number readFrom: (aString copyWithout: $+)) asFloat ]
]

{ #category : 'kinds' }
JinjaCaseReader >> function: aString [

	^ (JinjaCaseFunctions in: environment) functionNamed: aString
]

{ #category : 'kinds' }
JinjaCaseReader >> integer: aString [

	^ Integer readFrom: aString
]

{ #category : 'kinds' }
JinjaCaseReader >> iterator: anArray [

	^ JinjaSequenceIterator on: (self valueOf: anArray)
]

{ #category : 'kinds' }
JinjaCaseReader >> markup: aString [

	^ JinjaMarkup on: aString
]

{ #category : 'kinds' }
JinjaCaseReader >> newStyle: anArray [
	"The array has the name of a function that translates, and the function."

	^ (JinjaCaseFunctions in: environment) newStyle: anArray first around: (self valueOf: anArray second)
]

{ #category : 'kinds' }
JinjaCaseReader >> range: anArray [

	^ JinjaRange from: anArray first to: anArray second by: anArray third
]

{ #category : 'initialization' }
JinjaCaseReader >> readEscaping: aBooleanOrDictionary [

	aBooleanOrDictionary isDictionary ifFalse: [ ^ environment autoescape: aBooleanOrDictionary ].
	environment autoescapeWhen: [ :name |
		name ifNil: [ aBooleanOrDictionary at: 'string' ] ifNotNil: [ (aBooleanOrDictionary at: 'names') at: name ifAbsent: [ false ] ] ]
]

{ #category : 'private' }
JinjaCaseReader >> readGlobals: aDictionaryOrNil [

	aDictionaryOrNil ifNil: [ ^ self ].
	(self valueOf: aDictionaryOrNil) associationsDo: [ :each | environment globalAt: each key put: each value ]
]

{ #category : 'kinds' }
JinjaCaseReader >> set: anArray [

	^ (self valueOf: anArray) asSet
]

{ #category : 'initialization' }
JinjaCaseReader >> setEnvironment: settings templates: templates [

	environment := JinjaEnvironment new.
	environment loader: (JinjaDictionaryLoader on: templates).
	self class syntaxSettings keysAndValuesDo: [ :name :selector |
		settings at: name ifPresent: [ :value | environment syntax perform: selector with: value ] ].
	self readEscaping: (settings at: 'autoescape' ifAbsent: [ false ]).
	settings
		at: 'undefined'
		ifPresent: [ :name | environment undefinedClass: (self class environment at: ('Jinja' , name) asSymbol) ].
	settings at: 'finalize' ifPresent: [ :value | environment finalizeBlock: (self valueOf: value) ].
	environment isImmutable: (settings at: 'sandbox' ifAbsent: [ '' ]) = 'ImmutableSandboxedEnvironment'.
	settings
		at: 'filters'
		ifPresent: [ :functions | functions keysAndValuesDo: [ :name :value | environment filterAt: name put: (self valueOf: value) ] ].
	settings
		at: 'tests'
		ifPresent: [ :functions | functions keysAndValuesDo: [ :name :value | environment testAt: name put: (self valueOf: value) ] ].
	(settings at: 'extensions' ifAbsent: [ #(  ) ]) do: [ :each |
		self addExtension: (self class extensions at: each) new for: settings ]
]

{ #category : 'kinds' }
JinjaCaseReader >> tuple: anArray [

	^ JinjaTuple withAll: (self valueOf: anArray)
]

{ #category : 'reading' }
JinjaCaseReader >> valueOf: anObject [

	anObject isDictionary ifTrue: [ ^ self valueOfDictionary: anObject ].
	^ (anObject isCollection and: [ anObject isString not ])
		  ifTrue: [ anObject collect: [ :each | self valueOf: each ] as: Array ]
		  ifFalse: [ anObject ]
]

{ #category : 'reading' }
JinjaCaseReader >> valueOfDictionary: aDictionary [

	aDictionary at: 'object' ifPresent: [ :name |
			^ (JinjaCaseFunctions in: environment)
				  objectNamed: name
				  attributes: ((aDictionary at: 'attributes') collect: [ :each | self valueOf: each ]) ].
	^ self perform: (self class kinds at: aDictionary keys first) with: aDictionary values first
]
