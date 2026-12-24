"
I test names without a value, and the classes that treat them more strictly or more mildly.
"
Class {
	#name : 'JinjaUndefinedTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Values',
	#package : 'Jinja-Tests',
	#tag : 'Values'
}

{ #category : 'tests' }
JinjaUndefinedTest >> testChainable [

	environment undefinedClass: JinjaChainableUndefined.
	self assertExpressions: #( 'missing.a.b["c"]' '' 'missing.a | default(1)' '1' ).
	self assertExpressionsFail: #( #( 'missing.a + 1' 'UndefinedError' '''missing'' is undefined' ) )
]

{ #category : 'tests' }
JinjaUndefinedTest >> testConditionalWithoutElse [

	self assertExpressions: #( '1 if false' '' ).
	self assertExpressionsFail:
		#( #( '(1 if false).a' 'UndefinedError' 'the inline if-expression on line 1 evaluated to false and no else section was defined.' ) )
]

{ #category : 'tests' }
JinjaUndefinedTest >> testDebug [

	environment undefinedClass: JinjaDebugUndefined.
	self assertExpressions: #( 'missing' '{{ missing }}' '{}.a' '{{ no such element: dict object[''a''] }}' )
]

{ #category : 'tests' }
JinjaUndefinedTest >> testDefault [

	self assertExpressions:
		#( 'missing' '' 'missing | default("none")' 'none' 'missing is defined' 'False' 'missing or 1' '1' 'missing == other'
		   'True' 'missing | list' '[]' 'missing ~ "a"' 'a' '[missing]' '[Undefined]' 'missing | length' '0' ).
	self assertExpressionsFail:
		#( #( 'missing.name' 'UndefinedError' '''missing'' is undefined' )
		   #( 'missing + 1' 'UndefinedError' '''missing'' is undefined' ) #( 'missing()' 'UndefinedError' '''missing'' is undefined' )
		   #( '{}.a.b' 'UndefinedError' '''dict object'' has no attribute ''a''' )
		   #( '[][0].b' 'UndefinedError' 'list object has no element 0' ) )
]

{ #category : 'tests' }
JinjaUndefinedTest >> testStrict [

	environment undefinedClass: JinjaStrictUndefined.
	self assertExpressions: #( 'missing is defined' 'False' 'missing | default("none")' 'none' ).
	self assertExpressionsFail:
		#( #( 'missing' 'UndefinedError' '''missing'' is undefined' ) #( 'missing or 1' 'UndefinedError' '''missing'' is undefined' )
		   #( 'missing == 1' 'UndefinedError' '''missing'' is undefined' )
		   #( 'missing | list' 'UndefinedError' '''missing'' is undefined' ) )
]
