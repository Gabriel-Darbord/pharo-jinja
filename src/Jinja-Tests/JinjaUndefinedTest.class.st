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
JinjaUndefinedTest >> testAsAnArgument [
	"Which error comes first is the order in which Python looks at the arguments."

	self assertExpressions:
		#( '"a" | tojson(missing)' '"a"' '0 | map | list' '[]' 'missing is sequence' 'True' 'missing is iterable' 'True' ).
	self assertExpressionsFail: #( #( '[1] | tojson(missing)' 'UndefinedError' '''missing'' is undefined' )
		   #( '[1] | indent(missing)' 'UndefinedError' '''missing'' is undefined' )
		   #( '[1] | wordwrap(5, true, missing)' 'UndefinedError' '''missing'' is undefined' )
		   #( '"a" | wordwrap(missing)' 'UndefinedError' '''missing'' is undefined' )
		   #( '5 | map | list' 'FilterArgumentError' 'map requires a filter argument' )
		   #( '5 | map("upper") | list' 'TypeError' '''int'' object is not iterable' ) )
]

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
JinjaUndefinedTest >> testMethodBeforeItsArguments [

	self assertExpressionsFail: #( #( 'nope.find([1] + "a")' 'UndefinedError' '''nope'' is undefined' )
		   #( '[1][5].find([1] + "a")' 'UndefinedError' 'list object has no element 5' )
		   #( '"a".nope([1] + "a")' 'TypeError' 'can only concatenate list (not "str") to list' ) )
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

{ #category : 'tests' }
JinjaUndefinedTest >> testStrictAsAnArgument [

	environment undefinedClass: JinjaStrictUndefined.
	self assertExpressions: #( 'missing is sequence' 'False' '"a b" | wordwrap(5, missing)' 'a b' ).
	#( 'missing is iterable' '"a" | attr(missing)' '5 | join(missing)' '[1] | map(missing) | list' '{} | xmlattr(missing)'
	   '"abc" | wordwrap(2, missing)' '[1] | indent(1, blank=missing)' ) do: [ :each |
			self assertExpressionsFail: { {
					each.
					'UndefinedError'.
					'''missing'' is undefined' } } ].
	self assertExpressionsFail: #( #( '5 | dictsort(missing)' 'AttributeError' '''int'' object has no attribute ''items''' )
		   #( '5 | max(missing)' 'TypeError' '''int'' object is not iterable' ) )
]

{ #category : 'tests' }
JinjaUndefinedTest >> testWithSafeText [
	"Markup of Python joins what has the method `__html__`, and a chainable undefined value has it."

	environment undefinedClass: JinjaChainableUndefined.
	self assertExpressions: #( '("<b>" | safe) + missing.a' '<b>' ).
	self assertExpressionsFail: #( #( 'missing + ("<b>" | safe)' 'UndefinedError' '''missing'' is undefined' )
		   #( '"<b>" + missing' 'UndefinedError' '''missing'' is undefined' )
		   #( '("<b>" | safe) * missing' 'TypeError' '''ChainableUndefined'' object cannot be interpreted as an integer' ) ).
	environment undefinedClass: JinjaUndefined.
	self assertExpressionsFail: #( #( '("<b>" | safe) + missing' 'UndefinedError' '''missing'' is undefined' ) )
]
