"
I hold what several templates have in common: how their tags look, where they are loaded from, their filters, tests and globals, and what they may do.

```smalltalk
| environment |
environment := JinjaEnvironment new.
environment filterAt: 'shout' put: [ :text | text asUppercase , '!' ].
environment globalAt: 'site' put: 'Pharo'.
(environment templateFromString: '{{ site | shout }}') render
	""'PHARO!'""
```

Without other settings:

- A template made from a string, or loaded by a name that ends in `.html`, `.htm` or `.xml`, escapes what it writes for HTML. See `autoescape:`.
- A template can send no message to the objects of the program. See `JinjaPolicy`.
- A rendering has a limit for its time and for its size. See `JinjaLimits`.
- A name that has no value is written as nothing. See `undefinedClass:`.

I keep the templates that I have loaded, and load one again when its source has changed.
"
Class {
	#name : 'JinjaEnvironment',
	#superclass : 'Object',
	#instVars : [
		'syntax',
		'loader',
		'globals',
		'filters',
		'tests',
		'extensions',
		'undefinedClass',
		'policy',
		'limits',
		'escaping',
		'isImmutable',
		'templates',
		'finalizeBlock'
	],
	#classVars : [
		'Default'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'accessing' }
JinjaEnvironment class >> default [
	"Answer the environment of the templates that are made without one. It has the settings of a new environment, and nobody may change them."

	^ Default ifNil: [ Default := self new ]
]

{ #category : 'accessing' }
JinjaEnvironment class >> escapesByDefault: aNameOrNil [
	"Answer what `select_autoescape` of Jinja does: a template without a name may be HTML too."

	aNameOrNil ifNil: [ ^ true ].
	^ #( '.html' '.htm' '.xml' ) anySatisfy: [ :each | aNameOrNil asLowercase endsWith: each ]
]

{ #category : 'accessing' }
JinjaEnvironment class >> maximumTemplates [
	"Answer how many templates I keep once they are loaded, as many as Jinja."

	^ 400
]

{ #category : 'class initialization' }
JinjaEnvironment class >> reset [
	"Forget what was read from the pragmas of the library. This is needed after one of its methods with a pragma has changed."

	JinjaType resetMembers.
	JinjaObject resetMembers.
	Default := nil
]

{ #category : 'accessing' }
JinjaEnvironment >> addExtension: anExtension [

	extensions := extensions copyWith: anExtension.
	anExtension addTo: self
]

{ #category : 'accessing' }
JinjaEnvironment >> addFunctionsOf: aCallablesClass [
	"Add the filters, tests and functions that the pragmas of a subclass of JinjaCallables declare."

	(JinjaLibraryFunction allIn: aCallablesClass) keysAndValuesDo: [ :name :function |
		(self perform: function kind) at: name put: function ]
]

{ #category : 'accessing' }
JinjaEnvironment >> autoescape: aBoolean [
	"Say whether templates escape what they write for HTML, whatever their names are."

	self autoescapeWhen: [ :name | aBoolean ]
]

{ #category : 'accessing' }
JinjaEnvironment >> autoescapeWhen: aBlock [
	"The block gets the name of a template, or nil for one made from a string."

	escaping := aBlock
]

{ #category : 'testing' }
JinjaEnvironment >> escapesTemplateNamed: aNameOrNil [

	^ escaping value: aNameOrNil
]

{ #category : 'templates' }
JinjaEnvironment >> expressionFromString: aString [
	"Answer an expression that gives a value instead of a text."

	^ JinjaExpression from: aString environment: self
]

{ #category : 'accessing' }
JinjaEnvironment >> extensions [

	^ extensions
]

{ #category : 'accessing' }
JinjaEnvironment >> filterAt: aString put: aBlockOrFunction [
	"The first argument is the value before the bar."

	filters at: aString put: (self functionFrom: aBlockOrFunction named: aString)
]

{ #category : 'accessing' }
JinjaEnvironment >> filters [

	^ filters
]

{ #category : 'accessing' }
JinjaEnvironment >> finalizeBlock [

	^ finalizeBlock
]

{ #category : 'accessing' }
JinjaEnvironment >> finalizeBlock: aBlockOrFunction [
	"The block gets each value before it is written, and answers what to write instead."

	finalizeBlock := aBlockOrFunction ifNotNil: [ self functionFrom: aBlockOrFunction named: 'finalize' ]
]

{ #category : 'templates' }
JinjaEnvironment >> forgetTemplates [
	"Load each template again when it is needed."

	templates := OrderedDictionary new
]

{ #category : 'private' }
JinjaEnvironment >> functionFrom: aBlockOrFunction named: aString [

	^ aBlockOrFunction isBlock
		  ifTrue: [ (JinjaFunction on: aBlockOrFunction) name: aString ]
		  ifFalse: [ aBlockOrFunction ]
]

{ #category : 'accessing' }
JinjaEnvironment >> functionNamed: aString of: aKind [
	"Answer the filter or test, or nil. The kind is #filters or #tests."

	^ (aKind = #filters
		   ifTrue: [ filters ]
		   ifFalse: [ tests ]) at: aString ifAbsent: [ nil ]
]

{ #category : 'accessing' }
JinjaEnvironment >> globalAt: aString put: aValue [

	globals at: aString put: aValue
]

{ #category : 'accessing' }
JinjaEnvironment >> globals [
	"Answer the values that every template can read, by name."

	^ globals
]

{ #category : 'initialization' }
JinjaEnvironment >> initialize [

	super initialize.
	syntax := JinjaSyntax new.
	filters := JinjaBuiltin allIn: JinjaFilters.
	tests := JinjaBuiltin allIn: JinjaTests.
	globals := JinjaBuiltin allIn: JinjaGlobals.
	extensions := #(  ).
	undefinedClass := JinjaUndefined.
	policy := JinjaPolicy new.
	limits := JinjaLimits new.
	isImmutable := false.
	self autoescapeWhen: [ :name | self class escapesByDefault: name ].
	self forgetTemplates
]

{ #category : 'accessing' }
JinjaEnvironment >> isImmutable [
	"Answer whether a template can not even change the lists and dictionaries that it has made itself."

	^ isImmutable
]

{ #category : 'accessing' }
JinjaEnvironment >> isImmutable: aBoolean [

	isImmutable := aBoolean
]

{ #category : 'private' }
JinjaEnvironment >> keep: aTemplate at: aString [
	"The oldest template goes when there are too many."

	templates removeKey: aString ifAbsent: [ ].
	templates size >= self class maximumTemplates ifTrue: [ templates removeKey: templates keys first ].
	templates at: aString put: aTemplate
]

{ #category : 'accessing' }
JinjaEnvironment >> limits [

	^ limits
]

{ #category : 'accessing' }
JinjaEnvironment >> limits: aLimits [

	limits := aLimits
]

{ #category : 'private' }
JinjaEnvironment >> load: aString [

	| source |
	source := loader sourceNamed: aString.
	^ (JinjaTemplate from: source text name: aString environment: self) origin: source
]

{ #category : 'accessing' }
JinjaEnvironment >> loader [

	^ loader
]

{ #category : 'accessing' }
JinjaEnvironment >> loader: aLoader [

	loader := aLoader.
	self forgetTemplates
]

{ #category : 'accessing' }
JinjaEnvironment >> newline [
	"Answer what ends a line in the output."

	^ syntax newlineSequence
]

{ #category : 'templates' }
JinjaEnvironment >> parserOn: aString name: aNameOrNil [
	"Answer a parser that knows my delimiters and the tags of my extensions."

	^ (JinjaParser on: aString syntax: syntax name: aNameOrNil)
		  tags: self tags;
		  yourself
]

{ #category : 'accessing' }
JinjaEnvironment >> policy [

	^ policy
]

{ #category : 'copying' }
JinjaEnvironment >> postCopy [
	"A copy has the same settings, and can change them for itself."

	super postCopy.
	syntax := syntax copy.
	filters := filters copy.
	tests := tests copy.
	globals := globals copy.
	policy := policy copy.
	limits := limits copy.
	self forgetTemplates
]

{ #category : 'accessing' }
JinjaEnvironment >> syntax [
	"Answer how tags look, and what happens to the space around them. Change it before the first template is made."

	^ syntax
]

{ #category : 'accessing' }
JinjaEnvironment >> syntax: aSyntax [

	syntax := aSyntax
]

{ #category : 'accessing' }
JinjaEnvironment >> tags [
	"Answer the extensions by the names of their tags."

	| tags |
	tags := Dictionary new.
	extensions do: [ :extension | extension tags do: [ :each | tags at: each put: extension ] ].
	^ tags
]

{ #category : 'templates' }
JinjaEnvironment >> templateFromString: aString [

	^ JinjaTemplate from: aString name: nil environment: self
]

{ #category : 'templates' }
JinjaEnvironment >> templateNamed: aString [
	"Answer the template, which is loaded when that has not happened yet or when its source has changed."

	| template |
	loader ifNil: [ JinjaTypeError signal: 'no loader for this environment specified' ].
	template := templates at: aString ifAbsent: [ nil ].
	(template isNotNil and: [ template isCurrent ]) ifTrue: [ ^ template ].
	template := self load: aString.
	self keep: template at: aString.
	^ template
]

{ #category : 'templates' }
JinjaEnvironment >> templateNamed: aString from: aTemplate [
	"Answer the template that another one names. A subclass can take names as relative to the one of the other template."

	^ self templateNamed: aString
]

{ #category : 'templates' }
JinjaEnvironment >> templateNamedAny: names [
	"Answer the first of the templates that exists."

	names do: [ :each |
			[ ^ self templateNamed: each ]
				on: JinjaTemplateNotFound
				do: [ :error | error return ] ].
	^ JinjaTemplatesNotFound new
		  names: names;
		  signal: 'none of the templates given were found: ' , (', ' join: names)
]

{ #category : 'accessing' }
JinjaEnvironment >> testAt: aString put: aBlockOrFunction [
	"The first argument is the value before `is`."

	tests at: aString put: (self functionFrom: aBlockOrFunction named: aString)
]

{ #category : 'accessing' }
JinjaEnvironment >> tests [

	^ tests
]

{ #category : 'accessing' }
JinjaEnvironment >> undefinedClass [
	"Answer the class of what a name without a value stands for."

	^ undefinedClass
]

{ #category : 'accessing' }
JinjaEnvironment >> undefinedClass: aClass [
	"Use JinjaStrictUndefined for an error instead of an empty text, JinjaChainableUndefined to read attributes of nothing, or JinjaDebugUndefined to see the name in the output."

	undefinedClass := aClass
]
