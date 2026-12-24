"
I test how text is escaped for HTML.
"
Class {
	#name : 'JinjaEscapingTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Environment',
	#package : 'Jinja-Tests',
	#tag : 'Environment'
}

{ #category : 'running' }
JinjaEscapingTest >> setUp [

	super setUp.
	environment autoescape: true
]

{ #category : 'tests' }
JinjaEscapingTest >> testAutoescapeTag [

	self assert: '{% autoescape false %}{{ "<" }}{% endautoescape %}{{ "<" }}' renders: '<&lt;'.
	environment autoescape: false.
	self assert: '{% autoescape true %}{{ "<" }}{% endautoescape %}{{ "<" }}' renders: '&lt;<'.
	self
		assert: '{% autoescape on %}{{ x }}{% endautoescape %}'
		with: {
				('on' -> true).
				('x' -> '<') }
		renders: '&lt;'
]

{ #category : 'tests' }
JinjaEscapingTest >> testAutoescapeWhen [

	environment autoescapeWhen: [ :name | name = 'escaped' ].
	self useTemplates: {
			('escaped' -> '{{ "<" }}').
			('plain' -> '{{ "<" }}') }.
	self assert: (environment templateNamed: 'escaped') render equals: '&lt;'.
	self assert: (environment templateNamed: 'plain') render equals: '<'
]

{ #category : 'tests' }
JinjaEscapingTest >> testDefault [
	"Without a setting, a template from a string and one of HTML or XML are escaped."

	environment := JinjaEnvironment new.
	self useTemplates: (#( 'a.html' 'a.htm' 'a.xml' 'A.HTML' 'a.txt' 'a.html.txt' 'a' ) collect: [ :each | each -> '{{ "<" }}' ]).
	self assert: '{{ "<" }}' renders: '&lt;'.
	#( 'a.html' 'a.htm' 'a.xml' 'A.HTML' ) do: [ :each | self assert: (environment templateNamed: each) render equals: '&lt;' ].
	#( 'a.txt' 'a.html.txt' 'a' ) do: [ :each | self assert: (environment templateNamed: each) render equals: '<' ]
]

{ #category : 'tests' }
JinjaEscapingTest >> testFilters [

	self assertExpressions:
		#( '{"a": "<"} | xmlattr' ' a="&lt;"' '"http://a.org" | urlize' '<a href="http://a.org" rel="noopener">http://a.org</a>'
		   '{"a": "<"} | tojson' '{"a": "\u003c"}' '"<b>a</b>" | striptags' 'a' '["<", "<" | safe] | join("|")'
		   '&lt;|<' )
]

{ #category : 'tests' }
JinjaEscapingTest >> testMacroAndBlockGiveSafeText [

	self assert: '{% macro m(x) %}<{{ x }}>{% endmacro %}{{ m("&") }}' renders: '<&amp;>'.
	self assert: '{% set b %}<{{ "&" }}>{% endset %}{{ b }}' renders: '<&amp;>'.
	self assert: '{% filter upper %}<{{ "&" }}>{% endfilter %}' renders: '<&AMP;>'
]

{ #category : 'tests' }
JinjaEscapingTest >> testMarkup [
	"A safe string escapes what is added to it."

	self
		assert: '{{ link + name }}'
		with: {
				('link' -> (JinjaMarkup on: '<a>')).
				('name' -> '<b>') }
		renders: '<a>&lt;b&gt;'.
	self assertExpressions:
		#( '("<%s>" | safe) % "<"' '<&lt;>' '("<{}>" | safe).format("<")' '<&lt;>' '(", " | safe).join(["<", ">"])'
		   '&lt;, &gt;' '("<a>" | safe).upper()' '<A>' )
]

{ #category : 'tests' }
JinjaEscapingTest >> testWhatIsEscaped [

	self assert: '<b>{{ text }}</b>' with: { ('text' -> '<a href="x">&''') } renders: '<b>&lt;a href=&#34;x&#34;&gt;&amp;&#39;</b>'.
	self assert: '{{ (x | safe) ~ x }}' with: { ('x' -> '<') } renders: '<&lt;'.
	self assertExpressions:
		#( '"<" | safe' '<' '"<" | e' '&lt;' '"<" | e | e' '&lt;' '"<" | forceescape' '&lt;' '["<"]' '[&#39;&lt;&#39;]'
		   '5' '5' )
]
