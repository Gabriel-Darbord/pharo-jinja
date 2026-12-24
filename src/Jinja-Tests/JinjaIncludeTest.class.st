"
I test include.
"
Class {
	#name : 'JinjaIncludeTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Templates',
	#package : 'Jinja-Tests',
	#tag : 'Templates'
}

{ #category : 'running' }
JinjaIncludeTest >> setUp [

	super setUp.
	self useTemplates: {
			('show' -> '[{{ x }}]').
			('set' -> '{% set x = 5 %}').
			('list' -> '{% for i in items %}{% include "item" %}{% endfor %}').
			('item' -> '{{ i }}{{ loop }},') }
]

{ #category : 'tests' }
JinjaIncludeTest >> testContext [

	self assert: '{% include "show" %}' with: { ('x' -> 1) } renders: '[1]'.
	self assert: '{% set x = 2 %}{% include "show" %}' renders: '[2]'.
	self assert: '{% for x in [1, 2] %}{% include "show" %}{% endfor %}' renders: '[1][2]'.
	self assert: '{% include "show" without context %}' with: { ('x' -> 1) } renders: '[]'
]

{ #category : 'tests' }
JinjaIncludeTest >> testFirstOfSeveral [

	self assert: '{% include ["nothing", "show"] %}' with: { ('x' -> 1) } renders: '[1]'.
	self assert: (self errorOf: '{% include ["nothing", "none"] %}' with: #(  )) class equals: JinjaTemplatesNotFound.
	self assert: '{% include ["nothing", "none"] ignore missing %}' renders: ''
]

{ #category : 'tests' }
JinjaIncludeTest >> testMissing [

	self assert: '{% include "nothing" ignore missing %}a' renders: 'a'.
	self assert: '{% include "nothing" %}' fails: JinjaTemplateNotFound saying: 'nothing'
]

{ #category : 'tests' }
JinjaIncludeTest >> testTemplateAsAValue [

	self
		assert: '{% include other %}'
		with: {
				('other' -> (environment templateNamed: 'show')).
				('x' -> 3) }
		renders: '[3]'
]

{ #category : 'tests' }
JinjaIncludeTest >> testVariablesOfTheOtherTemplateStayThere [

	self assert: '{% include "set" %}{{ x }}' renders: ''
]
