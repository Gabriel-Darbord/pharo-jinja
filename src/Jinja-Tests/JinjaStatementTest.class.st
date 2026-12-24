"
I test the statements that have no test class of their own: if, for, set, with, raw, filter and comments.
"
Class {
	#name : 'JinjaStatementTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Language',
	#package : 'Jinja-Tests',
	#tag : 'Language'
}

{ #category : 'tests' }
JinjaStatementTest >> testBlockWithoutParent [

	self assert: '<{% block a %}{{ x }}{% endblock a %}>' with: { ('x' -> 1) } renders: '<1>'.
	self assert: '{% for i in [1, 2] %}{% block a scoped %}{{ i }}{% endblock %}{% endfor %}' renders: '12'
]

{ #category : 'tests' }
JinjaStatementTest >> testComment [

	self assert: 'a{# {{ x }} {% if %} #}b' renders: 'ab'
]

{ #category : 'tests' }
JinjaStatementTest >> testFilterBlock [

	self assert: '{% filter upper | replace("B", "-") %}ab{{ "cb" }}{% endfilter %}' renders: 'A-C-'
]

{ #category : 'tests' }
JinjaStatementTest >> testFor [

	self assert: '{% for x in seq %}[{{ x }}]{% endfor %}' with: { ('seq' -> #( 1 2 3 )) } renders: '[1][2][3]'
]

{ #category : 'tests' }
JinjaStatementTest >> testForElse [

	| source |
	source := '{% for x in seq %}{{ x }}{% else %}nothing{% endfor %}'.
	self assert: source with: { ('seq' -> #(  )) } renders: 'nothing'.
	self assert: source renders: 'nothing'.
	self assert: source with: { ('seq' -> #( 7 )) } renders: '7'
]

{ #category : 'tests' }
JinjaStatementTest >> testForOverDictionaryGivesTheKeys [

	self assert: '{% for x in {"b": 1, "a": 2} %}{{ x }}{% endfor %}' renders: 'ba'
]

{ #category : 'tests' }
JinjaStatementTest >> testForUnpacks [

	self
		assert: '{% for key, value in d.items() %}{{ key }}={{ value }};{% endfor %}'
		with: { ('d' -> (OrderedDictionary new
				  at: 'a' put: 1;
				  at: 'b' put: 2;
				  yourself)) }
		renders: 'a=1;b=2;'.
	self assert: '{% for a, (b, c) in [(1, (2, 3))] %}{{ a + b + c }}{% endfor %}' renders: '6'
]

{ #category : 'tests' }
JinjaStatementTest >> testForWithFilter [

	self
		assert: '{% for x in range(6) if x is even %}{{ loop.index }}:{{ x }} {% endfor %}' renders: '1:0 2:2 3:4 ';
		assert: '{% for x in range(3) if x > 5 %}{{ x }}{% else %}none{% endfor %}' renders: 'none'
]

{ #category : 'tests' }
JinjaStatementTest >> testIf [

	| source |
	source := '{% if a %}one{% elif b %}two{% else %}three{% endif %}'.
	self assert: source with: { ('a' -> true) } renders: 'one'.
	self assert: source with: { ('b' -> 1) } renders: 'two'.
	self assert: source renders: 'three'
]

{ #category : 'tests' }
JinjaStatementTest >> testLoopCycleAndChanged [

	self
		assert: '{% for x in range(4) %}{{ loop.cycle("odd", "even") }} {% endfor %}' renders: 'odd even odd even ';
		assert: '{% for x in [1, 1, 2, 2, 1] %}{% if loop.changed(x) %}{{ x }}{% endif %}{% endfor %}' renders: '121'
]

{ #category : 'tests' }
JinjaStatementTest >> testLoopNeighbours [

	self
		assert: '{% for x in "abc" %}{{ loop.previtem | default("-") }}{{ x }}{{ loop.nextitem | default("-") }} {% endfor %}'
		renders: '-ab abc bc- '
]

{ #category : 'tests' }
JinjaStatementTest >> testLoopOutsideOfItsLoopIsUndefined [

	self assert: '{% for x in [1] %}{% endfor %}{{ loop is defined }}' renders: 'False'
]

{ #category : 'tests' }
JinjaStatementTest >> testLoopVariables [

	self
		assert:
		'{% for x in "abc" %}{{ loop.index }}{{ loop.index0 }}{{ loop.revindex }}{{ loop.revindex0 }}{{ loop.first }}{{ loop.last }}{{ loop.length }} {% endfor %}'
		renders: '1032TrueFalse3 2121FalseFalse3 3210FalseTrue3 '
]

{ #category : 'tests' }
JinjaStatementTest >> testNamespaceKeepsWhatALoopSets [

	self
		assert: '{% set ns = namespace(sum=0) %}{% for x in [1, 2, 3] %}{% set ns.sum = ns.sum + x %}{% endfor %}{{ ns.sum }}'
		renders: '6'
]

{ #category : 'tests' }
JinjaStatementTest >> testRaw [

	self assert: '{% raw %}{{ x }}{% if %}{# #}{% endraw %}' renders: '{{ x }}{% if %}{# #}'
]

{ #category : 'tests' }
JinjaStatementTest >> testRecursiveLoop [

	self
		assert: '{% for x in tree recursive %}<{{ x.name }}{{ loop.depth }}{% if x.kids %}{{ loop(x.kids) }}{% endif %}>{% endfor %}'
		with: { ('tree' -> { {
				 ('name' -> 'a').
				 ('kids' -> {
					  { ('name' -> 'b') } asDictionary.
					  { ('name' -> 'c') } asDictionary }) } asDictionary }) }
		renders: '<a1<b2><c2>>'
]

{ #category : 'tests' }
JinjaStatementTest >> testSet [

	self
		assert: '{% set x = 3 %}{{ x }}' renders: '3';
		assert: '{% set a, b = 1, 2 %}{{ b }}{{ a }}' renders: '21'
]

{ #category : 'tests' }
JinjaStatementTest >> testSetBlock [

	self
		assert: '{% set x %}a{{ 1 + 1 }}{% endset %}[{{ x }}]' renders: '[a2]';
		assert: '{% set x | upper | replace("A", "b") %}aha{% endset %}{{ x }}' renders: 'bHb'
]

{ #category : 'tests' }
JinjaStatementTest >> testVariableOfLoopEndsWithTheLoop [

	self assert: '{% set x = 1 %}{% for x in [5] %}{% endfor %}{{ x }}' renders: '1'.
	self assert: '{% set n = 0 %}{% for x in [1, 2] %}{% set n = n + x %}{{ n }}{% endfor %}{{ n }}' renders: '120'
]

{ #category : 'tests' }
JinjaStatementTest >> testWith [

	self
		assert: '{% set a = 1 %}{% with a = 2, b = a %}{{ a }}{{ b }}{% endwith %}{{ a }}' renders: '211';
		assert: '{% with %}{% set x = 1 %}{{ x }}{% endwith %}{{ x }}' renders: '1'
]
