"
I test what templates say they need. The variables are those of `find_undeclared_variables` in the module `meta` of Jinja, and the templates those of `find_referenced_templates`.
"
Class {
	#name : 'JinjaRequirementsTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Templates',
	#package : 'Jinja-Tests',
	#tag : 'Templates'
}

{ #category : 'private' }
JinjaRequirementsTest >> assert: aString needs: names [

	self assert: (self needsOf: aString) variables equals: names
]

{ #category : 'private' }
JinjaRequirementsTest >> needsOf: aString [

	^ (environment templateFromString: aString) requirements
]

{ #category : 'tests' }
JinjaRequirementsTest >> testExpression [

	self assert: (environment expressionFromString: 'price * 2 > limit') requirements variables equals: #( 'limit' 'price' )
]

{ #category : 'tests' }
JinjaRequirementsTest >> testFunctions [

	| needs |
	needs := self needsOf: '{{ range(3) | list | sum }}{{ dict(a=1) }}{{ x is odd }}{{ x | sum }}'.
	self assert: needs functions equals: #( 'dict' 'range' ).
	self assert: needs variables equals: #( 'x' ).
	self assert: needs filters equals: #( 'list' 'sum' ).
	self assert: needs tests equals: #( 'odd' )
]

{ #category : 'tests' }
JinjaRequirementsTest >> testTemplates [

	| needs |
	needs := self needsOf: '{% extends "base" %}{% import "m" as m %}{% from "n" import a %}{% include ["x", "y"] ignore missing %}'.
	self assert: needs templates equals: #( 'base' 'm' 'n' 'x' 'y' ).
	self deny: needs hasComputedTemplates
]

{ #category : 'tests' }
JinjaRequirementsTest >> testTemplatesThatAreComputed [

	| needs |
	needs := self needsOf: '{% include name ~ ".html" %}{% include ["x", y] %}'.
	self assert: needs templates equals: #( 'x' ).
	self assert: needs hasComputedTemplates
]

{ #category : 'tests' }
JinjaRequirementsTest >> testVariables [

	self assert: 'a' needs: #(  ).
	self assert: '{{ b.c }}{{ a[d] }}' needs: #( 'a' 'b' 'd' ).
	self assert: '{% set a = b %}{{ a }}' needs: #( 'b' ).
	self assert: '{{ a }}{% set a = 1 %}' needs: #( 'a' ).
	self assert: '{% if x %}{% set a = 1 %}{% endif %}{{ a }}' needs: #( 'a' 'x' )
]

{ #category : 'tests' }
JinjaRequirementsTest >> testVariablesOfParts [

	self assert: '{% for x in xs if x > y %}{{ x }}{{ loop.index }}{{ z }}{% else %}{{ x }}{% endfor %}' needs: #( 'x' 'xs' 'y' 'z' ).
	self assert: '{% macro m(a, b=c) %}{{ a ~ b ~ d }}{{ caller() }}{% endmacro %}{{ m(e) }}' needs: #( 'c' 'd' 'e' ).
	self assert: '{% block t %}{{ title }}{{ super() }}{{ self.t() }}{% endblock %}' needs: #( 'title' ).
	self assert: '{% with a = b %}{{ a }}{% endwith %}{% filter indent(n) %}{{ c }}{% endfilter %}' needs: #( 'b' 'c' 'n' )
]
