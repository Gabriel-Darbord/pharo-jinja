"
I test macro, call and caller.
"
Class {
	#name : 'JinjaMacroTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Language',
	#package : 'Jinja-Tests',
	#tag : 'Language'
}

{ #category : 'tests' }
JinjaMacroTest >> testCallBlock [

	self
		assert: '{% macro box(title) %}<{{ title }}>{{ caller() }}</>{% endmacro %}{% call box("t") %}in{% endcall %}'
		renders: '<t>in</>'
]

{ #category : 'tests' }
JinjaMacroTest >> testCallBlockWithArguments [

	self
		assert:
		'{% macro each(items) %}{% for x in items %}{{ caller(x) }}{% endfor %}{% endmacro %}{% call(x) each([1, 2]) %}[{{ x }}]{% endcall %}'
		renders: '[1][2]'
]

{ #category : 'tests' }
JinjaMacroTest >> testDefaults [

	self
		assert: '{% macro m(a, b=2, c=b) %}{{ a }}{{ b }}{{ c }}|{% endmacro %}{{ m(1) }}{{ m(1, 5) }}{{ m(c=3, a=1) }}'
		renders: '122|155|123|'
]

{ #category : 'tests' }
JinjaMacroTest >> testMacroAttributes [

	self
		assert:
		'{% macro m(a, b=1) %}{{ caller }}{% endmacro %}{{ m.name }}{{ m.arguments }}{{ m.catch_kwargs }}{{ m.catch_varargs }}{{ m.caller }}'
		renders: 'm(''a'', ''b'')FalseFalseTrue'
]

{ #category : 'tests' }
JinjaMacroTest >> testMacroIsAValue [

	self assert: '{% macro a() %}A{% endmacro %}{% macro run(m) %}<{{ m() }}>{% endmacro %}{{ run(a) }}' renders: '<A>'
]

{ #category : 'tests' }
JinjaMacroTest >> testMacroSeesTheTemplate [

	self assert: '{% set x = 1 %}{% macro m() %}{{ x }}{% endmacro %}{% set x = 2 %}{{ m() }}' renders: '2'
]

{ #category : 'tests' }
JinjaMacroTest >> testMissingArgumentIsUndefined [

	self assert: '{% macro m(a) %}[{{ a }}{{ a is defined }}]{% endmacro %}{{ m() }}' renders: '[False]'
]

{ #category : 'tests' }
JinjaMacroTest >> testRecursiveMacro [

	self assert: '{% macro count(n) %}{{ n }}{% if n %}{{ count(n - 1) }}{% endif %}{% endmacro %}{{ count(3) }}' renders: '3210'
]

{ #category : 'tests' }
JinjaMacroTest >> testTooManyArguments [

	self
		assert: '{% macro m(a) %}{% endmacro %}{{ m(1, 2) }}'
		fails: JinjaTypeError
		saying: 'macro ''m'' takes not more than 1 argument(s)'.
	self
		assert: '{% macro m(a) %}{% endmacro %}{{ m(b=1) }}'
		fails: JinjaTypeError
		saying: 'macro ''m'' takes no keyword argument ''b'''
]

{ #category : 'tests' }
JinjaMacroTest >> testVarargsAndKwargs [

	self assert: '{% macro m(a) %}{{ a }}{{ varargs }}{{ kwargs }}{% endmacro %}{{ m(1, 2, 3, x=4) }}' renders: '1(2, 3){''x'': 4}'
]
