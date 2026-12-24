"
I test trans and gettext.
"
Class {
	#name : 'JinjaTranslationTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Environment',
	#package : 'Jinja-Tests',
	#tag : 'Environment'
}

{ #category : 'running' }
JinjaTranslationTest >> setUp [

	super setUp.
	self useTranslations: JinjaTranslations new
]

{ #category : 'tests' }
JinjaTranslationTest >> testContext [

	self assert: '{% trans "menu" %}Open{% endtrans %}' renders: 'menu:Open'.
	self assert: '{% trans "menu" n=2 %}{{ n }} file{% pluralize %}{{ n }} files{% endtrans %}' renders: 'menu:2 files'
]

{ #category : 'tests' }
JinjaTranslationTest >> testErrors [

	self
		assert: '{% trans %}{{ a.b }}{% endtrans %}'
		fails: JinjaSyntaxError
		saying: 'expected token ''end of print statement'', got ''.'''.
	self
		assert: '{% trans %}a{% if x %}{% endif %}{% endtrans %}'
		fails: JinjaSyntaxError
		saying: 'control structures in translatable sections are not allowed; saw `if`'
]

{ #category : 'tests' }
JinjaTranslationTest >> testNewStyle [

	self useTranslations: (JinjaTranslations new usesNewStyle: true).
	self assert: '{{ gettext("Hello %(name)s!", name="Ada") }}' renders: 'Hallo Ada!'.
	self assert: '{{ ngettext("%(count)s cup", "%(count)s cups", 2, count=2) }}' renders: '2 Tassen'
]

{ #category : 'tests' }
JinjaTranslationTest >> testPlural [

	| source |
	source := '{% trans count=n %}{{ count }} cup{% pluralize %}{{ count }} cups{% endtrans %}'.
	self assert: source with: { ('n' -> 1) } renders: '1 Tasse'.
	self assert: source with: { ('n' -> 3) } renders: '3 Tassen'
]

{ #category : 'tests' }
JinjaTranslationTest >> testText [

	self assert: '{% trans %}Hello{% endtrans %}' renders: 'Hallo'.
	self assert: '{% trans %}Other{% endtrans %}' renders: 'Other'.
	self assert: '{{ _("Hello") }} {{ gettext("Hello") }}' renders: 'Hallo Hallo'
]

{ #category : 'tests' }
JinjaTranslationTest >> testTrimmed [

	self
		assert: '{% trans trimmed %}
		Hello
	{% endtrans %}'
		renders: 'Hallo'.
	self useTranslations: (JinjaTranslations new trims: true).
	self assert: '{% trans %} Hello {% endtrans %}{% trans notrimmed %} Hello {% endtrans %}' renders: 'Hallo Hello '
]

{ #category : 'tests' }
JinjaTranslationTest >> testVariables [

	self assert: '{% trans %}Hello {{ name }}!{% endtrans %}' with: { ('name' -> 'Ada') } renders: 'Hallo Ada!'.
	self assert: '{% trans name="ada" | title %}Hello {{ name }}!{% endtrans %}' renders: 'Hallo Ada!'.
	self assert: '{% trans %}100% {{ name }}{% endtrans %}' with: { ('name' -> 'tea') } renders: '100% tea'
]

{ #category : 'running' }
JinjaTranslationTest >> useTranslations: translations [
	"German for a few texts."

	| german |
	german := {
		          ('Hello' -> 'Hallo').
		          ('Hello %(name)s!' -> 'Hallo %(name)s!').
		          ('%(count)s cup' -> '%(count)s Tasse').
		          ('%(count)s cups' -> '%(count)s Tassen') } asDictionary.
	environment := JinjaEnvironment new.
	environment autoescape: false.
	environment addExtension: (translations
			 gettext: [ :text | german at: text ifAbsent: [ text ] ];
			 ngettext: [ :one :many :count |
					 german at: (count = 1
								  ifTrue: [ one ]
								  ifFalse: [ many ]) ];
			 pgettext: [ :context :text | context , ':' , text ];
			 npgettext: [ :context :one :many :count |
					 context , ':' , (count = 1
							  ifTrue: [ one ]
							  ifFalse: [ many ]) ];
			 yourself)
]
