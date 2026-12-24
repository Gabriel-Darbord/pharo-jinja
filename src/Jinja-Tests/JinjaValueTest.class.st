"
I test which Pharo object is seen as which Python value.
"
Class {
	#name : 'JinjaValueTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Values',
	#package : 'Jinja-Tests',
	#tag : 'Values'
}

{ #category : 'tests' }
JinjaValueTest >> testComparisonNamesTheTypesInTheirOrder [

	self assertExpressionsFail: #( #( '1 > "a"' 'TypeError' '''>'' not supported between instances of ''int'' and ''str''' )
		   #( '[1] >= ["a"]' 'TypeError' '''>='' not supported between instances of ''int'' and ''str''' )
		   #( '(1, 2) <= (1, "a")' 'TypeError' '''<='' not supported between instances of ''int'' and ''str''' )
		   #( 'one > two' 'UndefinedError' '''one'' is undefined' ) )
]

{ #category : 'tests' }
JinjaValueTest >> testConstantsAreNotSharedByRenderings [
	"A template can change a list that is inside of a constant tuple. The next rendering must not see it."

	{
		('{% set x = ([1], 2) %}{% set _ = x[0].append(3) %}{{ x }}' -> '([1, 3], 2)').
		('{% set x = ([1], 2) * 1 %}{% set _ = x[0].append(3) %}{{ x }}' -> '([1, 3], 2)').
		('{% set x = (({"a": 1},),) %}{% set _ = x[0][0].update(b=2) %}{{ x }}' -> '(({''a'': 1, ''b'': 2},),)') } do: [ :each |
			| template |
			template := environment templateFromString: each key.
			2 timesRepeat: [ self assert: template render equals: each value ] ]
]

{ #category : 'tests' }
JinjaValueTest >> testDictionaryIsMadeAfterItsValues [

	self
		assert: '{{ {[x]: 2, 3: x // 0} }}'
		with: { ('x' -> 1) } asDictionary
		fails: JinjaZeroDivisionError
		saying: 'integer division or modulo by zero'
]

{ #category : 'tests' }
JinjaValueTest >> testDictionaryKeys [

	self assertExpressions: #( '{1: "a", 1.0: "b", true: "c"}' '{1: ''c''}' '{(1, 2): "a"}[(1, 2)]' 'a' ).
	self assertExpressionsFail: #( #( '{[1]: 2}' 'TypeError' 'unhashable type: ''list''' ) )
]

{ #category : 'tests' }
JinjaValueTest >> testEquality [

	self assertExpressions:
		#( '[1, 2] == [1, 2]' 'True' '(1, 2) == [1, 2]' 'False' '{"a": 1} == {"a": 1.0}' 'True' '"1" == 1' 'False' 'none == false'
		   'False' )
]

{ #category : 'tests' }
JinjaValueTest >> testPrintCollections [

	self assertExpressions:
		#( '[1, 2.5, "a", none, true]' '[1, 2.5, ''a'', None, True]' '(1,)' '(1,)' '[[1, 2], {"a": (1, "x")}]'
		   '[[1, 2], {''a'': (1, ''x'')}]' '{}' '{}' '{"a": 1}.items() | list' '[(''a'', 1)]' )
]

{ #category : 'tests' }
JinjaValueTest >> testPrintStringsInCollections [
	"As repr does: with the other quotes when the text has one, and with the characters that can not be seen as escapes."

	self assertExpressions: #( '["it''s", ''say "x"'', "both '' and \""]' '["it''s", ''say "x"'', ''both \'' and "'']'
		   '["\t\n\r\\", "\x00\x7f", "\u200b"]' '[''\t\n\r\\'', ''\x00\x7f'', ''\u200b'']' '"it''s \t"' 'it''s 	' )
]

{ #category : 'tests' }
JinjaValueTest >> testTruth [

	self assertExpressions:
		#( '"yes" if [] else "no"' 'no' '"yes" if {} else "no"' 'no' '"yes" if "" else "no"' 'no' '"yes" if 0.0 else "no"'
		   'no' '"yes" if none else "no"' 'no' '"yes" if [0] else "no"' 'yes' '"yes" if range(0) else "no"'
		   'no' )
]
