"
I test the tests, which come after the word is.
"
Class {
	#name : 'JinjaTestTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Filters',
	#package : 'Jinja-Tests',
	#tag : 'Filters'
}

{ #category : 'tests' }
JinjaTestTest >> testComparison [

	self assertExpressions:
		#( '1 is eq 1' 'True' '1 is ne 1' 'False' '1 is lt 2' 'True' '2 is le 2' 'True' '2 is gt 1' 'True' '2 is ge 3' 'False' '1 is in [1, 2]'
		   'True' '1 is sameas 1' 'True' '1 is equalto(2)' 'False' '1 is lessthan 2' 'True' '1 is greaterthan 2' 'False' )
]

{ #category : 'tests' }
JinjaTestTest >> testDefined [

	self assertExpressions: #( 'missing is defined' 'False' 'missing is undefined' 'True' 'none is defined' 'True' )
]

{ #category : 'tests' }
JinjaTestTest >> testNames [

	self assertExpressions:
		#( '"upper" is filter' 'True' '"nope" is filter' 'False' '"odd" is test' 'True' '"nope" is test' 'False' )
]

{ #category : 'tests' }
JinjaTestTest >> testNumbers [

	self assertExpressions:
		#( '3 is odd' 'True' '4 is even' 'True' '9 is divisibleby 3' 'True' '1 is number' 'True' '1 is integer' 'True' '1.0 is float'
		   'True' 'true is boolean' 'True' 'true is integer' 'False' '1 is true' 'False' 'true is true' 'True' 'false is false'
		   'True' )
]

{ #category : 'tests' }
JinjaTestTest >> testText [

	self assertExpressions:
		#( '"abc" is lower' 'True' '"ABC" is upper' 'True' '"<" is escaped' 'False' '"<" | escape is escaped' 'True' )
]

{ #category : 'tests' }
JinjaTestTest >> testTypes [

	self assertExpressions:
		#( '"a" is string' 'True' '[1] is iterable' 'True' '"a" is iterable' 'True' '1 is iterable' 'False' '[1] is sequence'
		   'True' '{} is mapping' 'True' 'none is none' 'True' 'range is callable' 'True' '1 is callable' 'False' )
]
