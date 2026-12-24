"
I test the messages and lines of errors.
"
Class {
	#name : 'JinjaErrorTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Language',
	#package : 'Jinja-Tests',
	#tag : 'Language'
}

{ #category : 'asserting' }
JinjaErrorTest >> assert: aString failsAt: aLine saying: expected [

	| error |
	error := self errorOf: aString with: #(  ).
	self
		assert: {
				error class.
				error lineNumber.
				error messageText }
		equals: {
				JinjaSyntaxError.
				aLine.
				expected }
]

{ #category : 'tests' }
JinjaErrorTest >> testErrorInAnotherTemplate [

	| error |
	self useTemplates: { ('inner' -> '
{{ 1 // 0 }}') }.
	error := self
		         errorOf: '


{% include "inner" %}'
		         with: #(  ).
	self assert: error templateName equals: 'inner'.
	self assert: error lineNumber equals: 2.
	self assert: error description equals: 'line 2 of inner: integer division or modulo by zero'
]

{ #category : 'tests' }
JinjaErrorTest >> testErrorOfTheProgram [
	"An error of a filter of the program is not hidden."

	environment filterAt: 'broken' put: [ :value | self error: 'the program failed' ].
	self
		should: [ self render: '{{ 1 | broken }}' with: #(  ) ]
		raise: Error
		whoseDescriptionIncludes: 'the program failed'
		description: 'the error of the program'
]

{ #category : 'tests' }
JinjaErrorTest >> testKeyThatIsNoKeyInAPartThatIsComputed [
	"An operator, a filter, a test, a call or an attribute is computed before the rendering, and so is what it needs."

	{ '{% if false %}{{ {[1]: 2} | length }}{% endif %}'. '{% if false %}{{ [{[1]: 2}] | length }}{% endif %}'.
	'{% if false %}{{ {[1]: 2} | nofilter }}{% endif %}'. '{% if false %}{{ {[1]: 2} is notest }}{% endif %}'.
	'{{ {}.popitem() }}{{ {[1]: 2} | length }}'. '{{ x or {[1]: 2} | length }}' } do: [ :each |
		self assert: each fails: JinjaTypeError saying: 'unhashable type: ''list''' ]
]

{ #category : 'tests' }
JinjaErrorTest >> testKeyThatIsNoKeyInAPartThatIsNotReached [

	self
		assert: '{% if false %}{{ {[1]: 2} }}{% endif %}ok' renders: 'ok';
		assert: '{% if false %}{{ [{[1]: 2}] }}{% endif %}ok' renders: 'ok';
		assert: '{% if false %}{% set x = {[1]: 2} %}{% endif %}ok' renders: 'ok';
		assert: '{{ 1 or {[1]: 2} }}' renders: '1';
		assert: '{{ 1 or {[1]: 2} | length }}' renders: '1';
		assert: '{{ 1 < 0 < {[1]: 2} | length }}' renders: 'False';
		assert: '{{ {}.popitem() }}{{ {[1]: 2} }}' fails: JinjaKeyError saying: '''popitem(): dictionary is empty''';
		assert: '{{ {[1]: 2} }}' fails: JinjaTypeError saying: 'unhashable type: ''list'''
]

{ #category : 'tests' }
JinjaErrorTest >> testLineInsideAnExpression [

	| error |
	error := self
		         errorOf: '{{ [
1,
1 // 0
] }}'
		         with: #(  ).
	self assert: error class equals: JinjaZeroDivisionError.
	self assert: (error lineNumber between: 1 and: 3)
]

{ #category : 'tests' }
JinjaErrorTest >> testLineOfAnErrorWhileRendering [

	| error |
	error := self
		         errorOf: 'one
{{ 1 }}
{{ missing.name }}
four'
		         with: #(  ).
	self assert: error class equals: JinjaUndefinedError.
	self assert: error lineNumber equals: 3.
	self assert: error sourceLine equals: '{{ missing.name }}'.
	self assert: error description equals: 'line 3: ''missing'' is undefined'
]

{ #category : 'tests' }
JinjaErrorTest >> testNamesOfPython [

	self assert: (self errorOf: '{{ 1 // 0 }}' with: #(  )) pythonName equals: 'ZeroDivisionError'.
	self assert: (self errorOf: '{{' with: #(  )) pythonName equals: 'TemplateSyntaxError'
]

{ #category : 'tests' }
JinjaErrorTest >> testRefusedParts [
	"What Jinja has and this library does not is refused by name."

	self assert: (self errorOf: '{{ "a".encode() }}' with: #(  )) class equals: JinjaUnsupportedError.
	self assert: (self errorOf: '{{ (0 - 8) ** 0.5 }}' with: #(  )) class equals: JinjaUnsupportedError
]

{ #category : 'tests' }
JinjaErrorTest >> testSyntaxErrors [
	"The texts are those of Jinja."

	self assert: 'a{{ b' failsAt: 1 saying: 'unexpected end of template, expected ''end of print statement''.'.
	self assert: '{{ 1 + }}' failsAt: 1 saying: 'unexpected ''end of print statement'''.
	self assert: '{{ (1 }}' failsAt: 1 saying: 'unexpected ''}'', expected '')'''.
	self
		assert: '{% if a %}'
		failsAt: 1
		saying:
		'Unexpected end of template. Jinja was looking for the following tags: ''elif'' or ''else'' or ''endif''. The innermost block that needs to be closed is ''if''.'.
	self assert: '{% endif %}' failsAt: 1 saying: 'Encountered unknown tag ''endif''.'.
	self assert: '{% for a b in c %}{% endfor %}' failsAt: 1 saying: 'expected token ''in'', got ''b'''.
	self assert: '{% nothing %}' failsAt: 1 saying: 'Encountered unknown tag ''nothing''.'.
	self assert: '{{ a ? b }}' failsAt: 1 saying: 'unexpected char ''?'' at 5'.
	self assert: '{{ "a }}' failsAt: 1 saying: 'unexpected char ''"'' at 3'.
	self assert: '{# a' failsAt: 1 saying: 'Missing end of comment tag'
]

{ #category : 'tests' }
JinjaErrorTest >> testTagThatClosesAnother [

	self
		assert: '{% if a %}
{% for b in c %}
{% endif %}'
		failsAt: 3
		saying:
		'Encountered unknown tag ''endif''. You probably made a nesting mistake. Jinja is expecting this tag, but currently looking for ''endfor'' or ''else''. The innermost block that needs to be closed is ''for''.'
]

{ #category : 'tests' }
JinjaErrorTest >> testUnknownFilterAndTest [

	self assert: '{{ 1 | nothing }}' fails: JinjaAssertionError saying: 'No filter named ''nothing''.'.
	self assert: '{{ 1 is nothing }}' fails: JinjaAssertionError saying: 'No test named ''nothing''.'
]
