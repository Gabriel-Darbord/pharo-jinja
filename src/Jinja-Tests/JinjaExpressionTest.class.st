"
I test operators, their order, and literals.
"
Class {
	#name : 'JinjaExpressionTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Language',
	#package : 'Jinja-Tests',
	#tag : 'Language'
}

{ #category : 'tests' }
JinjaExpressionTest >> testArithmetic [

	self assertExpressions:
		#( '1 + 2 * 3' '7' '(1 + 2) * 3' '9' '7 / 2' '3.5' '6 / 2' '3.0' '7 // 2' '3' '-7 // 2' '-4' '-7 % 3' '2' '2 ** 10' '1024'
		   '2 ** -1' '0.5' '10 - 4 - 3' '3' '-3 | abs' '3' '1.0 + 1' '2.0' 'true + 1' '2' )
]

{ #category : 'tests' }
JinjaExpressionTest >> testAttributeBeforeElement [
	"`d.items` is the method, and `d['items']` is the element."

	self assertExpressions:
		#( '{"items": 5}["items"]' '5' '{"items": 5}.items() | list' '[(''items'', 5)]' '{"other": 5}.other' '5' )
]

{ #category : 'tests' }
JinjaExpressionTest >> testComparison [

	self assertExpressions:
		#( '1 < 2 < 3' 'True' '1 < 2 > 5' 'False' '1 == 1.0' 'True' '"a" != "b"' 'True' '2 >= 2' 'True' '"a" < "b"' 'True' '[1, 2] < [1, 3]'
		   'True' '1 == "1"' 'False' 'true == 1' 'True' )
]

{ #category : 'tests' }
JinjaExpressionTest >> testConcatenation [

	self assertExpressions:
		#( '1 ~ "a" ~ none' '1aNone' '"a" + "b"' 'ab' '"ab" * 3' 'ababab' '[1] + [2]' '[1, 2]' '(1,) * 2' '(1, 1)' )
]

{ #category : 'tests' }
JinjaExpressionTest >> testConditional [

	self assertExpressions: #( '1 if true else 2' '1' '1 if false else 2' '2' '1 if false' '' '"a" if 0 else "b" if 0 else "c"'
		   'c' )
]

{ #category : 'tests' }
JinjaExpressionTest >> testDictionaryAsADictionaryOfPharo [

	| value keys values |
	value := (environment expressionFromString: '{"b": 1, "a": 2}') value.
	self assert: value asOrderedDictionary equals: {
			('b' -> 1).
			('a' -> 2) } asOrderedDictionary.
	self assert: value asDictionary equals: {
			('b' -> 1).
			('a' -> 2) } asDictionary.
	keys := OrderedCollection new.
	values := OrderedCollection new.
	value keysDo: [ :each | keys add: each ].
	value valuesDo: [ :each | values add: each ].
	self assert: keys asArray equals: #( 'b' 'a' ).
	self assert: values asArray equals: #( 1 2 )
]

{ #category : 'tests' }
JinjaExpressionTest >> testExpressionAnswersTheValue [

	| expression |
	expression := environment expressionFromString: 'items | length > limit'.
	self assert: (expression valueWith: {
				 ('items' -> #( 1 2 3 )).
				 ('limit' -> 2) }).
	self assert: (environment expressionFromString: 'missing') value isNil
]

{ #category : 'tests' }
JinjaExpressionTest >> testFiltersBindTighterThanOperators [

	self assertExpressions: #( '"a" ~ "b" | upper' 'aB' '1 + -3 | abs' '4' '[3, 1] | sort | first' '1' '"a" | upper + "b"'
	   'Ab' )
]

{ #category : 'tests' }
JinjaExpressionTest >> testLiterals [

	self assertExpressions:
		#( '"a"' 'a' '''b''' 'b' '"a" "b"' 'ab' '12' '12' '1_000' '1000' '0x1F' '31' '0b11' '3' '0o17' '15' '1.5' '1.5' '2e3' '2000.0'
		   'true' 'True' 'False' 'False' 'none' 'None' '"\n\x41\u00e9" | length' '3' '[1, "a"]' '[1, ''a'']' '(1,)' '(1,)' '()' '()'
		   '1, 2' '(1, 2)' '{"a": 1, 2: none}' '{''a'': 1, 2: None}' )
]

{ #category : 'tests' }
JinjaExpressionTest >> testLogic [

	self assertExpressions:
		#( 'true and false' 'False' '1 and 2' '2' '0 or "x"' 'x' 'not 0' 'True' '[] or none' 'None' 'true or missing.x'
		   'True' )
]

{ #category : 'tests' }
JinjaExpressionTest >> testMembership [

	self assertExpressions:
		#( '1 in [1, 2]' 'True' '3 not in [1, 2]' 'True' '"b" in "abc"' 'True' '"a" in {"a": 1}' 'True' 'not 1 in [1]' 'False' )
]

{ #category : 'tests' }
JinjaExpressionTest >> testPowerGoesFromLeftToRight [
	"Not as in Python: Jinja reads `2 ** 3 ** 2` as `(2 ** 3) ** 2`."

	self assertExpressions: #( '2 ** 3 ** 2' '64' )
]

{ #category : 'tests' }
JinjaExpressionTest >> testSetIsACollection [
	"It can not be changed, so what makes a new collection of it answers a `Set`."

	| value same |
	value := (environment expressionFromString: 'letters.union(["b", 1])') valueWith: { ('letters' -> (Set with: 'a')) } asDictionary.
	same := Set withAll: #( 'a' 'b' 1 ).
	self assert: value equals: same.
	self assert: value hash equals: same hash.
	self assert: value equals: value copy.
	self
		assert: value
		equals:
		((environment expressionFromString: 'letters.union(["a", 1])') valueWith: { ('letters' -> (Set with: 'b')) } asDictionary).
	self deny: value equals: (Set withAll: #( 'a' 'b' 2 )).
	self deny: value equals: #( 'a' 'b' 1 ).
	self assert: (value collect: [ :each | each asString ]) equals: (Set withAll: #( 'a' 'b' '1' )).
	self assert: (value select: [ :each | each isString ]) equals: (Set withAll: #( 'a' 'b' )).
	self assert: (value reject: [ :each | each isString ]) equals: (Set with: 1).
	self assert: (value copyWith: 2) equals: (Set withAll: #( 'a' 'b' 1 2 )).
	self assert: value , #( 2 ) equals: (Set withAll: #( 'a' 'b' 1 2 )).
	self assert: value size equals: 3
]

{ #category : 'tests' }
JinjaExpressionTest >> testSlices [

	self assertExpressions:
		#( '[1, 2, 3, 4][1:3]' '[2, 3]' '[1, 2, 3, 4][:2]' '[1, 2]' '[1, 2, 3, 4][::2]' '[1, 3]' '[1, 2, 3, 4][::-1]'
		   '[4, 3, 2, 1]' '"abcdef"[-3:-1]' 'de' '(1, 2, 3)[1:]' '(2, 3)' '[1, 2][5:9]' '[]' '"abc"[2:0:-1]' 'cb' )
]

{ #category : 'tests' }
JinjaExpressionTest >> testSlicesErrors [
	"Python looks at the step before the other bounds."

	self assertExpressionsFail: #( #( '[1, 2, 3][-1:1.5:0]' 'ValueError' 'slice step cannot be zero' )
		   #( '"abc" | list + (1, 2)["a"::0]' 'ValueError' 'slice step cannot be zero' ) ).
	self assert: '{% set x = {"a": 1}[[]:2] %}' fails: JinjaTypeError saying: 'unhashable type: ''list'''
]

{ #category : 'tests' }
JinjaExpressionTest >> testSubscripts [

	self assertExpressions:
		#( '[1, 2, 3][0]' '1' '[1, 2, 3][-1]' '3' '"abc"[1]' 'b' '{"a": 5}["a"]' '5' '{"a": 5}.a' '5' '[7, 8].1' '8' '[1][9]' '' '{"a b": 1}["a b"]'
		   '1' )
]

{ #category : 'tests' }
JinjaExpressionTest >> testTestsBindTighterThanLogic [

	self assertExpressions:
		#( '3 is odd and 4 is even' 'True' 'not 3 is odd' 'False' '3 is not odd' 'False' '6 is divisibleby 3' 'True' '6 is divisibleby(4)'
		   'False' )
]
