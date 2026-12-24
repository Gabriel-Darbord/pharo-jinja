"
I test extends, block, super and self.
"
Class {
	#name : 'JinjaInheritanceTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Templates',
	#package : 'Jinja-Tests',
	#tag : 'Templates'
}

{ #category : 'tests' }
JinjaInheritanceTest >> testBlock [

	self useTemplates: { ('base' -> 'a{% block b %}base{% endblock %}c') }.
	self assert: '{% extends "base" %}outside{% block b %}own{% endblock %}' renders: 'aownc'.
	self assert: '{% extends "base" %}' renders: 'abasec'
]

{ #category : 'tests' }
JinjaInheritanceTest >> testDynamicParent [

	self useTemplates: {
			('one' -> '1{% block b %}{% endblock %}').
			('two' -> '2{% block b %}{% endblock %}') }.
	self assert: '{% extends name %}{% block b %}x{% endblock %}' with: { ('name' -> 'two') } renders: '2x'.
	self assert: '{% extends parent %}' with: { ('parent' -> (environment templateNamed: 'one')) } renders: '1'.
	self
		assert: '{% if a %}{% extends "one" %}{% endif %}alone{% block b %}x{% endblock %}'
		with: { ('a' -> false) }
		renders: 'alonex'
]

{ #category : 'tests' }
JinjaInheritanceTest >> testErrors [

	self
		assert: '{% block a %}{% endblock %}{% block a %}{% endblock %}'
		fails: JinjaAssertionError
		saying: 'block ''a'' defined twice'.
	self useTemplates: { ('base' -> '') }.
	self assert: '{% extends "base" %}{% extends "base" %}' fails: JinjaRuntimeError saying: 'extended multiple times'.
	self assert: (self errorOf: '{% extends "nothing" %}' with: #(  )) class equals: JinjaTemplateNotFound
]

{ #category : 'tests' }
JinjaInheritanceTest >> testNestedBlock [

	self useTemplates: { ('base' -> '{% block a %}<{% block b %}b{% endblock %}>{% endblock %}') }.
	self assert: '{% extends "base" %}{% block b %}own{% endblock %}' renders: '<own>'
]

{ #category : 'tests' }
JinjaInheritanceTest >> testRequiredBlock [

	self useTemplates: { ('base' -> '{% block b required %}{% endblock %}') }.
	self assert: '{% extends "base" %}{% block b %}own{% endblock %}' renders: 'own'.
	self assert: '{% extends "base" %}' fails: JinjaRuntimeError saying: 'Required block ''b'' not found'.
	self
		assert: '{% block b required %}text{% endblock %}'
		fails: JinjaSyntaxError
		saying: 'Required blocks can only contain comments or whitespace'
]

{ #category : 'tests' }
JinjaInheritanceTest >> testScopedBlock [
	"A block sees the variables of a loop around it only when it is scoped."

	self useTemplates:
		{ ('base' -> '{% for i in [1, 2] %}{% block a %}{% endblock %}{% block b scoped %}{% endblock %}{% endfor %}') }.
	self assert: '{% extends "base" %}{% block a %}({{ i }}){% endblock %}{% block b %}[{{ i }}]{% endblock %}' renders: '()[1]()[2]'
]

{ #category : 'tests' }
JinjaInheritanceTest >> testSelfGivesABlockAgain [

	self assert: '{% block title %}Page{% endblock %}: {{ self.title() }}' renders: 'Page: Page'
]

{ #category : 'tests' }
JinjaInheritanceTest >> testSuper [

	self useTemplates: {
			('base' -> '[{% block b %}1{% endblock %}]').
			('middle' -> '{% extends "base" %}{% block b %}{{ super() }}2{% endblock %}') }.
	self assert: '{% extends "middle" %}{% block b %}{{ super() }}3{% endblock %}' renders: '[123]'.
	self assert: '{% extends "middle" %}{% block b %}{{ super.super() }}3{% endblock %}' renders: '[13]'.
	self
		assert: (self errorOf: '{% block b %}{{ super() }}{% endblock %}' with: #(  )) messageText
		equals: 'there is no parent block called ''b''.'
]

{ #category : 'tests' }
JinjaInheritanceTest >> testVariablesOfTheChild [

	self useTemplates: { ('base' -> '{{ title }}|{% block b %}{% endblock %}') }.
	self assert: '{% extends "base" %}{% set title = "T" %}{% block b %}{{ title }}{% endblock %}' renders: 'T|T'
]
