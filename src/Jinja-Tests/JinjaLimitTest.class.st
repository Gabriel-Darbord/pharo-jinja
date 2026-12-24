"
I test the limits of time, memory, size and depth.
"
Class {
	#name : 'JinjaLimitTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Environment',
	#package : 'Jinja-Tests',
	#tag : 'Environment'
}

{ #category : 'asserting' }
JinjaLimitTest >> assertAll: templates failWithin: aDuration [

	self assertAll: templates with: #(  ) failWithin: aDuration
]

{ #category : 'asserting' }
JinjaLimitTest >> assertAll: templates with: aDictionary failWithin: aDuration [
	"Each template ends in an error of a limit, soon, and without most of the memory."

	templates do: [ :each |
			| error time |
			time := [ error := self errorOf: each with: aDictionary ] timeToRun.
			self assert: each -> error class equals: each -> JinjaLimitError.
			self assert: time < aDuration ]
]

{ #category : 'tests' }
JinjaLimitTest >> testDepth [

	self useTemplates: { ('itself' -> '{% include "itself" %}') }.
	#( '{% macro m() %}{{ m() }}{% endmacro %}{{ m() }}' '{% include "itself" %}' '{% for i in [1] recursive %}{{ loop([1]) }}{% endfor %}' )
		do: [ :each | self assert: each -> (self errorOf: each with: #(  )) class equals: each -> JinjaRecursionError ]
]

{ #category : 'tests' }
JinjaLimitTest >> testDepthOfTheSource [
	"The parser has a limit as well."

	{ '('. '['. 'not '. '-'. '{0:' } do: [ :each |
			| source error |
			source := String streamContents: [ :stream |
					          stream << '{{ '.
					          10000 timesRepeat: [ stream << each ] ].
			error := self errorOf: source with: #(  ).
			self assert: error class equals: JinjaSyntaxError.
			self assert: error messageText equals: 'too many nested parts' ]
]

{ #category : 'tests' }
JinjaLimitTest >> testDigits [

	self assertAll: #( '{{ 10 ** (10 ** 6) }}' '{{ 2 ** (10 ** 9) }}' '{{ ("f" * 10 ** 6) | int(base=16) }}' ) failWithin: 1 second.
	self assertExpressions: #( '("9" * 10 ** 6) | int' '0' '("9" * 10 ** 6) | float' 'inf' '("0." ~ "9" * 10 ** 6) | float'
	   '1.0' ).
	self
		assert: '{{ 10 ** 5000 }}'
		fails: JinjaValueError
		saying: 'Exceeds the limit (4300 digits) for integer string conversion'
]

{ #category : 'tests' }
JinjaLimitTest >> testGrowingValue [

	environment limits maximumSize: 100000.
	self
		assertAll: #( '{% set ns = namespace(x="a") %}{% for i in range(100) %}{% set ns.x = ns.x ~ ns.x %}{% endfor %}'
			   '{% set ns = namespace(x=10) %}{% for i in range(100) %}{% set ns.x = ns.x * ns.x %}{% endfor %}'
			   '{% set a = [1] %}{% for i in range(100) %}{% set _ = a.extend(a) %}{% endfor %}'
			   '{% set a = [1] %}{% for i in a %}{% set _ = a.append(1) %}{% endfor %}' )
		failWithin: 5 seconds
]

{ #category : 'tests' }
JinjaLimitTest >> testImageGoesOn [
	"A limit that is reached leaves nothing behind."

	self assertAll: #( '{% set a = "a" * 10 ** 9 %}' ) failWithin: 1 second.
	self assert: '{{ 1 + 1 }}' renders: '2'
]

{ #category : 'tests' }
JinjaLimitTest >> testKeyThatHoldsItselfTwice [
	"The tuple has 60 levels, and each one holds the next one twice."

	| start |
	start := '{% set ns = namespace(a=(1,)) %}{% for i in range(60) %}{% set ns.a = (ns.a, ns.a) %}{% endfor %}'.
	self
		assertAll:
			(#( '{{ {}.get(ns.a) }}' '{{ {ns.a: 1} }}' '{{ ns.a in {} }}' '{{ [ns.a] | unique | list }}' '{{ dict([(ns.a, 1)]) }}'
			    '{{ {}.fromkeys([ns.a]) }}' ) collect: [ :each | start , each ])
		failWithin: 2 seconds.
	self
		assertAll: { (start , '{{ letters.symmetric_difference([ns.a]) }}') }
		with: { ('letters' -> (Set with: 'a')) }
		failWithin: 2 seconds.
	self assertExpressions: #( '{((1, "a"), 2): "b"}[((true, "a"), 2.0)]' 'b' )
]

{ #category : 'tests' }
JinjaLimitTest >> testKeyWithALongText [

	self
		assertAll: #( '{% set a = "a" * 10 ** 6 %}{{ {}.get((a,) * 1000) }}' '{% set a = 10 ** 9999 %}{{ {}.get((a,) * 10 ** 6) }}' )
		failWithin: 2 seconds.
	self assertExpressions: #( '{"a" * 10 ** 6: 1}["a" * 10 ** 6]' '1' )
]

{ #category : 'tests' }
JinjaLimitTest >> testKeysWithTheSameHash [
	"The keys are chosen so that Pharo puts them all into the same place of a dictionary."

	| texts |
	texts := '{% set all = [] %}{% for i in range(20000) %}{% set _ = all.append("{0:015b}".format(i).replace("0", "njkjojve").replace("1", "unufzzbm")) %}{% endfor %}'.
	{
		('{% set d = {} %}{% for k in range(315) %}{% set x = (k*88869751)%268435456 %}{% set y = d.update(range(x, x + 1780*268435456, 268435456)|batch(2)|list) %}{% endfor %}{{ d|length }}'
		 -> '280350').
		('{% set d = {} %}{% for k in range(169) %}{% set x = (k*106096291)%268435456 %}{% for j in range(724) %}{% set y = d.setdefault(x + j*268435456, 1) %}{% endfor %}{% endfor %}{{ d|length }}'
		 -> '122356').
		('{{ numbers.union(range(0, 268435456 * 90000, 268435456)) | length }}' -> '90000').
		(texts , '{% set d = {}.fromkeys(all) %}{{ d.copy() == d }} {{ all | unique | list | length }} {{ dict(**d) | length }}'
		 -> 'True 20000 20000').
		(texts , '{{ "http://example.com" | urlize(rel=all | join(" ")) | length }}' -> '2420066') } do: [ :each |
			| text |
			self should: [ text := self render: each key with: { ('numbers' -> (Set with: 0)) } ] notTakeMoreThan: 8 seconds.
			self assert: text equals: each value ]
]

{ #category : 'tests' }
JinjaLimitTest >> testLargeCollectionOfTheProgram [
	"It is never copied as a whole."

	environment limits duration: 1 second.
	self
		assertAll:
			#( '{{ a }}' '{{ a | tojson }}' '{{ a | pprint }}' '{{ a.copy() }}' '{{ a[1:] | length }}' '{{ a | list }}' '{{ a | reverse | list }}'
			   '{{ a + [1] }}' '{{ a * 2 }}' '{{ a | sort }}' '{% for each in a %}{% endfor %}' '{{ a == a }}' '{{ a.count(5) }}'
			   '{{ a.index("b") }}' )
		with: { ('a' -> (1 to: 1000000000)) }
		failWithin: 5 seconds.
	self assert: '{{ a | length }} {{ a[5] }} {{ a | first }}' with: { ('a' -> (1 to: 1000000000)) } renders: '1000000000 6 1'
]

{ #category : 'tests' }
JinjaLimitTest >> testManyConstantTexts [
	"The texts become one, without copying the first ones again and again."

	| source template |
	source := String streamContents: [ :stream | 1000 timesRepeat: [ stream << '{{ "a" * 9999 }}' ] ].
	self should: [ template := environment templateFromString: source ] notTakeMoreThan: 5 seconds.
	self assert: template render size equals: 9999000
]

{ #category : 'tests' }
JinjaLimitTest >> testManyNamesAndManyIncludes [
	"An include sees all names, and does not copy them while the template is prepared."

	#( '{% set xN = 1 %}{% include "a" %}' '{% set xN = 1 %}{% import "a" as a with context %}'
	   '{% set xN = 1 %}{% block bN scoped %}{% endblock %}' ) do: [ :each |
			| source |
			source := String streamContents: [ :stream |
				          1 to: 4000 do: [ :index | stream << (each copyReplaceAll: 'N' with: index asString) ] ].
			self should: [ environment templateFromString: source ] notTakeMoreThan: 5 seconds ]
]

{ #category : 'tests' }
JinjaLimitTest >> testMemory [

	environment limits maximumMemory: 50000000.
	self
		assertAll:
			#( '{% set a = "a" * 10 ** 6 %}{% set all = [] %}{% for i in range(99999) %}{% set _ = all.append(a[1:]) %}{% endfor %}'
			   '{% set a = [1] * 10 ** 5 %}{% set all = [] %}{% for i in range(99999) %}{% set _ = all.append(a.copy()) %}{% endfor %}' )
		failWithin: 10 seconds
]

{ #category : 'tests' }
JinjaLimitTest >> testNamesWithTheSameHash [
	"A template with chosen names is prepared as fast as any other one."

	| names |
	names := JinjaDictTest new keysWithOneHash: 3000.
	#( '{{ {1} }}' '{% set {1} = 1 %}' '{% if {1} %}{% set {1} = 1 %}{% endif %}' '{% macro {1}() %}{% endmacro %}'
	   '{% block {1} %}{% endblock %}' ) do: [ :each |
			| source |
			source := String streamContents: [ :stream | names do: [ :name | stream << (each copyReplaceAll: '{1}' with: name) ] ].
			self should: [ self render: source with: #(  ) ] notTakeMoreThan: 3 seconds ]
]

{ #category : 'tests' }
JinjaLimitTest >> testRange [

	self assertExpressions: #( 'range(100000) | length' '100000' ).
	self
		assert: '{{ range(100001) }}'
		fails: JinjaOverflowError
		saying: 'Range too big. The sandbox blocks ranges larger than MAX_RANGE (100000).'
]

{ #category : 'tests' }
JinjaLimitTest >> testRepeatedMoreThanAnIndexCanSay [
	"Python refuses it for an empty value, too."

	#( '{{ [] * 2 ** 63 }}' '{{ "" * (-2 ** 63 - 1) }}' '{{ 2 ** 63 * () }}' '{{ "a" * 10 ** 30 }}' ) do: [ :each |
		self assert: each fails: JinjaOverflowError saying: 'cannot fit ''int'' into an index-sized integer' ].
	self assertExpressions: #( '() * (2 ** 63 - 1)' '()' '"a" * (-2 ** 63)' '' )
]

{ #category : 'tests' }
JinjaLimitTest >> testSearchInALongText [
	"The primitive that looks for a string in another one compares the whole part at each place, and nothing can stop it."

	self
		should: [
				self assertExpressions:
					#( '("a" * 10 ** 6 ~ "b") in ("a" * 2 * 10 ** 6)' 'False' '("a" * 2 * 10 ** 6).rfind("b" ~ "a" * 10 ** 6)'
					   '-1' '("a" * 10 ** 6 ~ "b").find("a" * 10 ** 5 ~ "b")' '900000' '("b" ~ "a" * 10 ** 6).rfind("b" ~ "a" * 10 ** 5)'
					   '0' ) ]
		notTakeMoreThan: 10 seconds
]

{ #category : 'tests' }
JinjaLimitTest >> testSizeOfARepeatedPart [
	"No part is too long, but all of them together are."

	environment limits maximumSize: 100000.
	self
		assertAll: #( '{% set a = "a" * 50000 %}{{ [a] * 50000 }}' '{% set a = "a" * 50000 %}{{ ([a] * 50000) | string | length }}'
			   '{% set a = "a" * 50000 %}{{ ([a] * 50000) | join }}' '{% set a = "a" * 50000 %}{{ ([a] * 50000) | tojson }}'
			   '{% set a = "a" * 50000 %}{{ ("{0}" * 30000).format(a) }}' '{% set a = "a" * 50000 %}{{ ("%(a)s" * 10000) % {"a": a} }}'
			   '{% set a = "a" * 50000 %}{{ a.replace("a", a) }}' '{% set a = "a" * 50000 %}{{ a.join(a) }}'
			   '{% set a = "a" * 50000 %}{{ a.translate({97: a}) }}' '{% set a = [0] * 50000 %}{{ ([a] * 50000) | sum(start=[]) }}' )
		failWithin: 5 seconds
]

{ #category : 'tests' }
JinjaLimitTest >> testSizeOfAValue [

	self
		assertAll:
			#( '{{ "a" * 10 ** 9 }}' '{{ [0] * 10 ** 9 }}' '{{ (0,) * 10 ** 9 }}' '{{ "a".center(10 ** 9) }}' '{{ "a".ljust(10 ** 9) }}'
			   '{{ "a".zfill(10 ** 9) }}' '{{ "\t".expandtabs(10 ** 9) }}' '{{ "%1000000000d" % 1 }}' '{{ "%.1000000000f" % 1 }}'
			   '{{ "{:1000000000}".format(1) }}' '{{ "{:.1000000000f}".format(1) }}' '{{ "a\nb" | indent(10 ** 9) }}'
			   '{{ [1] | batch(10 ** 9, 0) | list }}' '{{ [1] | tojson(indent=10 ** 9) }}' '{{ lipsum(10 ** 9) }}' '{{ lipsum(1, true, 10 ** 9, 10 ** 9 + 1) }}' )
		failWithin: 1 second
]

{ #category : 'tests' }
JinjaLimitTest >> testSizeOfTheOutput [

	environment limits maximumSize: 100.
	self assert: '{% for i in range(100) %}a{% endfor %}' renders: (String new: 100 withAll: $a).
	self assertAll: #( '{% for i in range(101) %}a{% endfor %}' '{% for i in range(10 ** 5) %}a{% endfor %}' ) failWithin: 1 second
]

{ #category : 'tests' }
JinjaLimitTest >> testTime [

	environment limits duration: 200 milliSeconds.
	self
		assertAll: #( '{% for a in range(99999) %}{% for b in range(99999) %}{% endfor %}{% endfor %}'
			   '{{ [1] | slice(10 ** 9) | list }}' '{% set a = "a " * 10 ** 6 %}{% for i in range(99999) %}{% set _ = a | title %}{% endfor %}'
			   '{{ ("a" * 10 ** 6) | wordwrap(1) }}' '{% macro m(n) %}{% for i in range(9) %}{{ m(n + 1) if n < 99 }}{% endfor %}{% endmacro %}{{ m(0) }}' )
		failWithin: 5 seconds
]

{ #category : 'tests' }
JinjaLimitTest >> testTimeIsForEachRendering [

	| template |
	environment limits duration: 300 milliSeconds.
	template := environment templateFromString: '{% for i in range(1000) %}{{ i }}{% endfor %}'.
	400 milliSeconds wait.
	self assert: (template render first: 5) equals: '01234'
]

{ #category : 'tests' }
JinjaLimitTest >> testTimeOfElementsLeftOut [
	"No element comes out, so the loop that asks for the next one is not in the template."

	environment limits duration: 200 milliSeconds.
	self
		assertAll: #( '{% set a = "A" * 10 ** 6 %}{{ ([a] * 1000) | unique | list | length }}'
			   '{% set a = "A" * 10 ** 6 %}{{ ([a] * 100000) | select("lower") | list | length }}'
			   '{% set a = "A" * 10 ** 6 %}{% for b in [a] * 100000 if b == a ~ "" and false %}{% endfor %}' )
		failWithin: 5 seconds
]

{ #category : 'tests' }
JinjaLimitTest >> testTimeOfPreparing [
	"All constants of a template share one time. Those that are left are computed when it is rendered."

	environment limits duration: 200 milliSeconds.
	{
		('{{ ("ab" * 4999) | sort | length }}' -> 500).
		('{% set a = [[[0] * 9999] * 9999] * 9999 %}' -> 10) } do: [ :each |
			| source |
			source := String streamContents: [ :stream | each value timesRepeat: [ stream << each key ] ].
			self should: [ environment templateFromString: source ] notTakeMoreThan: 5 seconds ]
]

{ #category : 'tests' }
JinjaLimitTest >> testTimeOfTheKeysOfASort [
	"To sort, each text is first made lower case."

	environment limits duration: 200 milliSeconds.
	self
		assertAll:
		#( '{% set a = "A" * 10 ** 6 %}{{ ([a] * 1000) | sort | length }}'
		   '{% set a = "A" * 10 ** 6 %}{{ ([a, a ~ "A"] * 500) | sort(true, true) | length }}' )
		failWithin: 5 seconds
]

{ #category : 'tests' }
JinjaLimitTest >> testValueThatHoldsItself [

	self assert: '{% set a = [1] %}{% set _ = a.append(a) %}{{ a }}' renders: '[1, [...]]'.
	self
		assert: '{% set a = [1] %}{% set _ = a.append(a) %}{{ a | tojson }}'
		fails: JinjaValueError
		saying: 'Circular reference detected'
]
