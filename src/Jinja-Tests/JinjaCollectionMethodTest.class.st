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
JinjaCollectionMethodTest >> testList [

	self assertExpressions:
		#( '[1, 2, 1].count(1)' '2' '["a", "b"].index("b")' '1' '[3, 1].copy()' '[3, 1]' '(1, 2, 2).count(2)' '2' ).
	self assertExpressionsFail: #( #( '[1].index(5)' 'ValueError' '5 is not in list' ) )
]

{ #category : 'tests' }
JinjaCollectionMethodTest >> testRange [

	self assertExpressions:
		#( 'range(3)' 'range(0, 3)' 'range(1, 9, 3) | list' '[1, 4, 7]' 'range(5, 0, -2) | list' '[5, 3, 1]' '3 in range(5)'
		   'True' 'range(10)[2:4]' 'range(2, 4)' ).
	self assertExpressionsFail: #( #( 'range(1, 2, 0)' 'ValueError' 'range() arg 3 must not be zero' ) )
]
