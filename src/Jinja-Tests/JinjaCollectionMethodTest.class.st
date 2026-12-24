"
I test the methods of lists, dictionaries, tuples and sets.
"
Class {
	#name : 'JinjaCollectionMethodTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Values',
	#package : 'Jinja-Tests',
	#tag : 'Values'
}

{ #category : 'tests' }
JinjaCollectionMethodTest >> testDictionary [

	self assertExpressions:
		#( '{"a": 1}.get("b", 2)' '2' '{"a": 1}.get("b")' 'None' '{"a": 1, "b": 2}.keys()' 'dict_keys([''a'', ''b''])'
		   '{"a": 1, "b": 2}.values()' 'dict_values([1, 2])' '{"a": 1}.items()' 'dict_items([(''a'', 1)])' '{"a": 1}.copy()'
		   '{''a'': 1}' '"a" in {"a": 1}.keys()' 'True' '{"b": 1, "a": 2} | list' '[''b'', ''a'']' )
]

{ #category : 'tests' }
JinjaCollectionMethodTest >> testDictionaryDefault [

	self
		assert: '{% set d = {"a": 1} %}{{ d.setdefault("a", 5) }} {{ d.setdefault("b", 2) }} {{ d.setdefault(3) }} {{ d }}'
		renders: '1 2 None {''a'': 1, ''b'': 2, 3: None}'.
	self assertExpressionsFail: #( #( '{}.setdefault([])' 'TypeError' 'unhashable type: ''list''' ) )
]

{ #category : 'tests' }
JinjaCollectionMethodTest >> testDictionaryPairs [

	self assertExpressionsFail:
		#( #( 'dict([[1, 2], [1]])' 'ValueError' 'dictionary update sequence element #1 has length 1; 2 is required' )
		   #( 'dict([1])' 'TypeError' 'cannot convert dictionary update sequence element #0 to a sequence' ) )
]

{ #category : 'tests' }
JinjaCollectionMethodTest >> testDictionaryPop [

	self
		assert: '{% set d = {"a": 1, "b": 2} %}{{ d.popitem() }} {{ d.pop("a") }} {{ d.pop("a", 0) }} {{ d }}'
		renders: '(''b'', 2) 1 0 {}'.
	self assertExpressions: #( '{}.pop([], 1)' '1' ).
	self assertExpressionsFail: #( #( '{}.popitem()' 'KeyError' '''popitem(): dictionary is empty''' )
		   #( '{}.pop("a")' 'KeyError' '''a''' ) #( '{1: 2}.pop([])' 'TypeError' 'unhashable type: ''list''' ) )
]

{ #category : 'tests' }
JinjaCollectionMethodTest >> testDictionaryViews [

	self assertExpressions:
		#( '{"a": 1}.keys().isdisjoint(["b"])' 'True' '{"a": 1}.keys().isdisjoint("abc")' 'False' '{"a": 1}.items().isdisjoint([("a", 1)])'
		   'False' '{"a": 1}.values().isdisjoint is defined' 'False' )
]

{ #category : 'tests' }
JinjaCollectionMethodTest >> testList [

	self assertExpressions:
		#( '[1, 2, 1].count(1)' '2' '["a", "b"].index("b")' '1' '[3, 1].copy()' '[3, 1]' '(1, 2, 2).count(2)' '2' ).
	self assertExpressionsFail: #( #( '[1].index(5)' 'ValueError' '5 is not in list' ) )
]

{ #category : 'tests' }
JinjaCollectionMethodTest >> testOrderOfTheChecks [
	"Python looks at the types of all arguments before it uses one."

	self assertExpressionsFail: #( #( '[].pop(none)' 'TypeError' '''NoneType'' object cannot be interpreted as an integer' )
		   #( '[].index(1, none)' 'TypeError' 'slice indices must be integers or have an __index__ method' ) )
]

{ #category : 'tests' }
JinjaCollectionMethodTest >> testRange [

	self assertExpressions:
		#( 'range(3)' 'range(0, 3)' 'range(1, 9, 3) | list' '[1, 4, 7]' 'range(5, 0, -2) | list' '[5, 3, 1]' '3 in range(5)'
		   'True' 'range(10)[2:4]' 'range(2, 4)' ).
	self assertExpressionsFail: #( #( 'range(1, 2, 0)' 'ValueError' 'range() arg 3 must not be zero' ) )
]

{ #category : 'tests' }
JinjaCollectionMethodTest >> testRangeSearch [

	self assertExpressions:
		#( 'range(5).count(2)' '1' 'range(5).count(9)' '0' 'range(1, 9, 2).index(5)' '2' 'range(5).index(true)' '1' ).
	self assertExpressionsFail: #( #( 'range(5).index(9)' 'ValueError' '9 is not in range' ) )
]

{ #category : 'tests' }
JinjaCollectionMethodTest >> testStrictUndefinedInCollections [
	"Python compares only with what could be equal."

	environment undefinedClass: JinjaStrictUndefined.
	self assertExpressions: #( 'nope in {"a": 1}.items()' 'False' 'nope in range(0)' 'False' ).
	self assertExpressionsFail: #( #( 'nope in range(5)' 'UndefinedError' '''nope'' is undefined' )
		   #( 'range(5).index(nope)' 'UndefinedError' '''nope'' is undefined' )
		   #( '("a", nope) in {"a": 1}.items()' 'UndefinedError' '''nope'' is undefined' ) )
]
