"
I test import, from, and the module of a template.
"
Class {
	#name : 'JinjaImportTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Templates',
	#package : 'Jinja-Tests',
	#tag : 'Templates'
}

{ #category : 'running' }
JinjaImportTest >> setUp [

	super setUp.
	self useTemplates:
		{ ('forms' -> '{% macro field(name) %}<{{ name }}{{ x }}>{% endmacro %}{% set version = 2 %}{% set _hidden = 3 %}text') }
]

{ #category : 'tests' }
JinjaImportTest >> testContext [

	self assert: '{% import "forms" as f %}{{ f.field("a") }}' with: { ('x' -> 1) } renders: '<a>'.
	self assert: '{% import "forms" as f with context %}{{ f.field("a") }}' with: { ('x' -> 1) } renders: '<a1>'
]

{ #category : 'tests' }
JinjaImportTest >> testFromImport [

	self assert: '{% from "forms" import field, version as v %}{{ field("a") }}{{ v }}' renders: '<a>2'.
	self
		assert: '{% from "forms" import nothing %}{{ nothing() }}'
		fails: JinjaUndefinedError
		saying: 'the template ''forms'' (imported on line 1) does not export the requested name ''nothing'''
]

{ #category : 'tests' }
JinjaImportTest >> testHiddenName [

	self assert: '{% import "forms" as f %}{{ f._hidden }}' renders: ''.
	self
		assert: '{% from "forms" import _hidden %}'
		fails: JinjaAssertionError
		saying: 'names starting with an underline can not be imported'
]

{ #category : 'tests' }
JinjaImportTest >> testImport [

	self assert: '{% import "forms" as f %}{{ f.field("a") }}{{ f.version }}' renders: '<a>2'.
	self assert: '{% import "forms" as f %}{{ f }}' renders: 'text'
]

{ #category : 'tests' }
JinjaImportTest >> testModule [
	"A program can use the macros of a template."

	| module |
	module := (environment templateNamed: 'forms') module.
	self assert: (module at: 'version') equals: 2.
	self assert: (module call: 'field' with: #( 'a' )) equals: '<a>'.
	self assert: module names sorted asArray equals: #( 'field' 'version' )
]
