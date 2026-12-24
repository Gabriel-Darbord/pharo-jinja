"
I have in Pharo what the tests of Jinja define in Python: small functions, and classes with one or two methods. The pragma `python:` has the name in Python.

The tests are the ones of Jinja 3.1.6, https://github.com/pallets/jinja, under the BSD licence.
"
Class {
	#name : 'JinjaCaseFunctions',
	#superclass : 'Object',
	#instVars : [
		'environment'
	],
	#category : 'Jinja-Comparison',
	#package : 'Jinja-Comparison'
}

{ #category : 'instance creation' }
JinjaCaseFunctions class >> in: anEnvironment [

	^ self new setEnvironment: anEnvironment
]

{ #category : 'accessing' }
JinjaCaseFunctions class >> translations [
	"Answer the German texts of the tests. Some depend on the context."

	| translations |
	translations := Dictionary newFromPairs:
		                #( 'missing' 'fehlend' 'watch out' 'pass auf' 'One user online' 'Ein Benutzer online' '%(user_count)s users online'
		                   '%(user_count)s Benutzer online' 'User: %(num)s' 'Benutzer: %(num)s' 'User: %(count)s' 'Benutzer: %(count)s' ).
	{
		#( 'Apple' 'Apfel' 'Apple' ).
		#( '%(num)s apple' '%(num)s Apfel' '%(num)s Apple' ).
		{
			'%(num)s apples'.
			('%(num)s {1}pfel' format: { (Character value: 196) }).
			'%(num)s Apples' } } do: [ :each |
		translations at: each first put: (Dictionary newFromKeys: #( nil 'fruit' ) andValues: each allButFirst) ].
	^ translations
]

{ #category : 'objects' }
JinjaCaseFunctions >> calculator: attributes [

	<pythonClass: 'test_mock_not_pass_arg_marker.<locals>.Calc'>
	^ JinjaCaseObject new function: (JinjaFunction on: [ 0 ])
]

{ #category : 'objects' }
JinjaCaseFunctions >> callableClass: attributes [

	<pythonClass: 'TestBug.test_pass_context_callable_class.<locals>.CallableClass'>
	^ JinjaCaseObject new function: (JinjaFunction withContext: [ :context | context at: 'hello' ])
]

{ #category : 'functions' }
JinjaCaseFunctions >> concatenation [

	<pythonFunction: 'test_regression.TestBug.test_keyword_folding.<locals>.<lambda>'>
	^ JinjaFunction withKeywords: [ :value :named | value , (named at: 'some') ]
]

{ #category : 'functions' }
JinjaCaseFunctions >> divisionByZero [

	<pythonFunction: 'test_debug.TestDebug.test_runtime_error.<locals>.test.<locals>.<lambda>'>
	^ JinjaFunction on: [ JinjaZeroDivisionError signal: 'division by zero' ]
]

{ #category : 'finalizing' }
JinjaCaseFunctions >> finalizeToTypeName [

	<pythonFunction: 'test_api.TestExtendedAPI.test_no_finalize_template_data.<locals>.<lambda>'>
	^ JinjaFunction on: [ :value | value jinjaType nameOf: value ]
]

{ #category : 'finalizing' }
JinjaCaseFunctions >> finalizeWithContext [

	<pythonFunction: 'test_api.TestExtendedAPI.test_context_finalize.<locals>.finalize'>
	^ JinjaFunction withContext: [ :context :value | value * (context at: 'scale') ]
]

{ #category : 'finalizing' }
JinjaCaseFunctions >> finalizeWithEnvironment [

	<pythonFunction: 'test_api.TestExtendedAPI.test_env_autoescape.<locals>.finalize'>
	^ JinjaFunction withContext: [ :context :value |
			  ' ' join: {
					  environment syntax variableStart.
					  (context run printOf: value).
					  environment syntax variableEnd } ]
]

{ #category : 'finalizing' }
JinjaCaseFunctions >> finalizeWithEscaping [

	<pythonFunction: 'test_api.TestExtendedAPI.test_eval_finalize.<locals>.finalize'>
	^ JinjaFunction withContext: [ :context :value | (context run textOf: context escaping isActive) , value ]
]

{ #category : 'finalizing' }
JinjaCaseFunctions >> finalizeWithoutNone [

	<pythonFunction: 'test_api.TestExtendedAPI.test_finalize.<locals>.<lambda>'>
	<pythonFunction: 'test_api.TestExtendedAPI.test_finalize_constant_expression.<locals>.<lambda>'>
	^ JinjaFunction on: [ :value | value ifNil: [ '' ] ]
]

{ #category : 'objects' }
JinjaCaseFunctions >> fooWithItems: attributes [

	<pythonClass: 'TestSyntax.test_implicit_subscribed_tuple.<locals>.Foo'>
	^ JinjaCaseObject new items: [ :key | key ]
]

{ #category : 'objects' }
JinjaCaseFunctions >> fooWithText: attributes [

	<pythonClass: 'TestFilter.test_title.<locals>.Foo'>
	^ JinjaCaseObject new text: 'foo-bar'
]

{ #category : 'functions' }
JinjaCaseFunctions >> fortyTwo [

	<pythonFunction: 'test_regression.TestBug.test_callable_defaults.<locals>.<lambda>'>
	^ JinjaFunction on: [ 42 ]
]

{ #category : 'accessing' }
JinjaCaseFunctions >> functionNamed: aString [

	^ self perform: (self selectorFor: aString with: #pythonFunction:)
]

{ #category : 'translating' }
JinjaCaseFunctions >> gettext [

	<pythonFunction: 'test_ext.gettext'>
	^ JinjaFunction withContext: [ :context :text | self translationOf: text context: nil in: context ]
]

{ #category : 'translating' }
JinjaCaseFunctions >> gettextAlias [

	<pythonFunction: 'ext._gettext_alias'>
	^ JinjaGettextAlias new
]

{ #category : 'translating' }
JinjaCaseFunctions >> gettextWithTag [

	<pythonFunction: 'test_ext.TestNewstyleInternationalization.test_autoescape_support.<locals>.<lambda>'>
	^ JinjaFunction on: [ :text | '<strong>Wert: %(name)s</strong>' ]
]

{ #category : 'functions' }
JinjaCaseFunctions >> isFoo [

	<pythonFunction: 'test_regression.TestBug.test_pass_context_with_select.<locals>.is_foo'>
	^ JinjaFunction withContext: [ :context :value | value = 'foo' ]
]

{ #category : 'objects' }
JinjaCaseFunctions >> magic: attributes [

	<pythonClass: 'Magic'>
	^ JinjaCaseObject new
		  attributes: attributes;
		  text: (self textOf: (attributes at: 'value'))
]

{ #category : 'objects' }
JinjaCaseFunctions >> magicWithTwoValues: attributes [

	<pythonClass: 'Magic2'>
	^ JinjaCaseObject new
		  attributes: attributes;
		  text: ('({1},{2})' format: {
						   (self textOf: (attributes at: 'value1')).
						   (self textOf: (attributes at: 'value2')) })
]

{ #category : 'functions' }
JinjaCaseFunctions >> matchesNothing [

	<pythonFunction: 'test_tests.TestTestsCase.test_multiple_tests.<locals>.matching'>
	^ JinjaFunction on: [ :value :pattern | false ]
]

{ #category : 'translating' }
JinjaCaseFunctions >> newStyle: aName around: aFunction [
	"Answer a function that puts the variables into the text itself."

	^ JinjaNewStyleTranslation on: aFunction name: aName
]

{ #category : 'translating' }
JinjaCaseFunctions >> ngettext [

	<pythonFunction: 'test_ext.ngettext'>
	^ JinjaFunction withContext: [ :context :one :many :count |
			  self
				  translationOf: (count = 1
						   ifTrue: [ one ]
						   ifFalse: [ many ])
				  context: nil
				  in: context ]
]

{ #category : 'functions' }
JinjaCaseFunctions >> nothing [

	<pythonFunction: 'test_security.TestSandbox.test_unsafe.<locals>.<lambda>'>
	^ JinjaFunction on: [ nil ]
]

{ #category : 'translating' }
JinjaCaseFunctions >> npgettext [

	<pythonFunction: 'test_ext.npgettext'>
	^ JinjaFunction withContext: [ :context :name :one :many :count |
			  self
				  translationOf: (count = 1
						   ifTrue: [ one ]
						   ifFalse: [ many ])
				  context: name
				  in: context ]
]

{ #category : 'accessing' }
JinjaCaseFunctions >> objectNamed: aString attributes: aDictionary [

	^ (self selectorFor: aString with: #pythonClass:)
		  ifNil: [ JinjaCaseObject new attributes: aDictionary ]
		  ifNotNil: [ :selector | self perform: selector with: aDictionary ]
]

{ #category : 'translating' }
JinjaCaseFunctions >> pgettext [

	<pythonFunction: 'test_ext.pgettext'>
	^ JinjaFunction withContext: [ :context :name :text | self translationOf: text context: name in: context ]
]

{ #category : 'functions' }
JinjaCaseFunctions >> runAttribute [

	<pythonFunction: 'test_security.TestStringFormatMap.test_indirect_call.<locals>.run'>
	^ JinjaFunction withContext: [ :context :value :argument |
		  context run call: (context run attribute: 'run' of: value) with: { argument } ]
]

{ #category : 'functions' }
JinjaCaseFunctions >> sameValue [

	<pythonFunction: 'test_core_tags.TestSet.test_block_filtered_set.<locals>._myfilter'>
	^ JinjaFunction on: [ :value :argument |
			  self assert: argument = ' xxx '.
			  value ]
]

{ #category : 'accessing' }
JinjaCaseFunctions >> selectorFor: aString with: aPragmaSelector [

	^ self class methods
		  detect: [ :method |
		  method pragmas anySatisfy: [ :each | each selector = aPragmaSelector and: [ each arguments first = aString ] ] ]
		  ifFound: [ :method | method selector ]
		  ifNone: [ nil ]
]

{ #category : 'initialization' }
JinjaCaseFunctions >> setEnvironment: anEnvironment [

	environment := anEnvironment
]

{ #category : 'objects' }
JinjaCaseFunctions >> stuff: attributes [

	<pythonClass: 'PrivateStuff'>
	<pythonClass: 'PublicStuff'>
	environment policy allow: #( #bar ) of: JinjaCaseStuff.
	^ JinjaCaseStuff new
]

{ #category : 'functions' }
JinjaCaseFunctions >> sumOfNamedArguments [

	<pythonFunction: 'test_lexnparse.TestSyntax.test_call.<locals>.<lambda>'>
	^ JinjaFunction withKeywords: [ :a :b :named |
			  '' join: {
					  a.
					  b.
					  (named at: 'c').
					  (named at: 'e').
					  (named at: 'g') } ]
]

{ #category : 'private' }
JinjaCaseFunctions >> textOf: aValue [
	"Answer what `str` does in Python."

	^ (JinjaRun in: environment) textOf: aValue
]

{ #category : 'translating' }
JinjaCaseFunctions >> translationOf: aString context: aNameOrNil in: aContext [

	| translation |
	(aContext valueNamed: 'LANGUAGE') = 'de' ifFalse: [ ^ aString ].
	translation := self class translations at: aString ifAbsent: [ aString ].
	^ translation isDictionary
		  ifTrue: [ translation at: aNameOrNil ]
		  ifFalse: [ translation ]
]

{ #category : 'functions' }
JinjaCaseFunctions >> undefinedFromStop [
	"Jinja makes an undefined value of a StopIteration."

	<pythonFunction: 'test_api.TestUndefined.test_stopiteration_is_undefined.<locals>.test'>
	^ JinjaFunction on: [ environment undefinedClass hint: 'value was undefined because a callable raised a StopIteration exception' ]
]

{ #category : 'translating' }
JinjaCaseFunctions >> userCount [

	<pythonFunction: 'test_ext.TestInternationalization.test_trans_plural_with_functions.<locals>.get_user_count'>
	^ JinjaFunction on: [ 1 ]
]

{ #category : 'functions' }
JinjaCaseFunctions >> variableI [

	<pythonFunction: 'test_regression.TestBug.test_pass_context_scoped_loop_vars.<locals>.test'>
	<pythonFunction: 'test_regression.TestBug.test_pass_context_in_blocks.<locals>.test'>
	<pythonFunction: 'test_regression.TestBug.test_pass_context_block_and_loop.<locals>.test'>
	^ JinjaFunction withContext: [ :context | context run textOf: (context at: 'i') ]
]

{ #category : 'functions' }
JinjaCaseFunctions >> variablesIAndJ [

	<pythonFunction: 'test_regression.TestBug.test_pass_context_loop_vars.<locals>.test'>
	^ JinjaFunction withContext: [ :context | '' join: (#( 'i' 'j' ) collect: [ :each | context run textOf: (context at: each) ]) ]
]
