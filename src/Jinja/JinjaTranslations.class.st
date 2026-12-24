"
I add the tag `trans` and the functions `_`, `gettext`, `ngettext`, `pgettext` and `npgettext`, which translate the texts of a template. Python calls me `jinja2.ext.i18n`.

I know no language. The program gives one block for each function, and a text without a translation stays as it is.

```smalltalk
(JinjaEnvironment new
	addExtension: (JinjaTranslations new
		gettext: [ :text | text = 'Hello %(name)s!' ifTrue: [ 'Bonjour %(name)s !' ] ifFalse: [ text ] ];
		ngettext: [ :one :many :count | count = 1 ifTrue: [ one ] ifFalse: [ many ] ]);
	templateFromString: '{% trans name=""Ada"" %}Hello {{ name }}!{% endtrans %}') render.
	""'Bonjour Ada !'""
```

With `usesNewStyle: true`, a function puts the variables into its text itself, as `{{ gettext(""Hello %(name)s!"", name=""Ada"") }}` does.
"
Class {
	#name : 'JinjaTranslations',
	#superclass : 'JinjaExtension',
	#instVars : [
		'gettext',
		'ngettext',
		'pgettext',
		'npgettext',
		'usesNewStyle',
		'trims'
	],
	#category : 'Jinja-Extensions',
	#package : 'Jinja',
	#tag : 'Extensions'
}

{ #category : 'accessing' }
JinjaTranslations >> addTo: anEnvironment [

	anEnvironment globalAt: '_' put: JinjaGettextAlias new.
	self functions keysAndValuesDo: [ :name :function | anEnvironment globalAt: name put: function ]
]

{ #category : 'accessing' }
JinjaTranslations >> functions [
	"Answer the functions that translate, by name."

	| functions |
	functions := {
		             ('gettext' -> gettext).
		             ('ngettext' -> ngettext).
		             ('pgettext' -> pgettext).
		             ('npgettext' -> npgettext) } collect: [ :each |
			             | function |
			             function := (JinjaFunction on: each value) name: each key.
			             each key -> (usesNewStyle
				              ifTrue: [ JinjaNewStyleTranslation on: function name: each key ]
				              ifFalse: [ function ]) ].
	^ functions asDictionary
]

{ #category : 'accessing' }
JinjaTranslations >> gettext: aBlock [
	"The block gets a text and answers its translation."

	gettext := aBlock
]

{ #category : 'initialization' }
JinjaTranslations >> initialize [

	super initialize.
	usesNewStyle := trims := false.
	self gettext: [ :text | text ].
	self pgettext: [ :context :text | text ].
	self ngettext: [ :singular :plural :number |
			number = 1
				ifTrue: [ singular ]
				ifFalse: [ plural ] ].
	self npgettext: [ :context :singular :plural :number |
			number = 1
				ifTrue: [ singular ]
				ifFalse: [ plural ] ]
]

{ #category : 'accessing' }
JinjaTranslations >> ngettext: aBlock [
	"The block gets the singular, the plural and the number, and answers the translation of one of them."

	ngettext := aBlock
]

{ #category : 'accessing' }
JinjaTranslations >> npgettext: aBlock [
	"The block gets a context, the singular, the plural and the number."

	npgettext := aBlock
]

{ #category : 'parsing' }
JinjaTranslations >> parse: aParser [

	^ (JinjaTranslationParser on: aParser)
		  usesNewStyle: usesNewStyle;
		  trims: trims;
		  parse
]

{ #category : 'accessing' }
JinjaTranslations >> pgettext: aBlock [
	"The block gets a context, which tells two uses of the same text apart, and the text."

	pgettext := aBlock
]

{ #category : 'accessing' }
JinjaTranslations >> tags [

	^ #( 'trans' )
]

{ #category : 'accessing' }
JinjaTranslations >> trims: aBoolean [
	"Say whether a `trans` block without `trimmed` or `notrimmed` makes one line of its text."

	trims := aBoolean
]

{ #category : 'accessing' }
JinjaTranslations >> usesNewStyle: aBoolean [
	"Say whether the functions put the variables into the text themselves. Say it before the environment gets me."

	usesNewStyle := aBoolean
]
