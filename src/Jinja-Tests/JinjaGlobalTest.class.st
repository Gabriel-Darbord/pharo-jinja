"
I test range, dict, namespace, cycler, joiner and lipsum.
"
Class {
	#name : 'JinjaGlobalTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Filters',
	#package : 'Jinja-Tests',
	#tag : 'Filters'
}

{ #category : 'tests' }
JinjaGlobalTest >> testCycler [

	self assertExpressions: #( '[cycler("a", "b")] | map(attribute="current") | list'
	   '[''a'']' )
]

{ #category : 'tests' }
JinjaGlobalTest >> testDict [

	self assertExpressions:
		#( 'dict(a=1, b=2)' '{''a'': 1, ''b'': 2}' 'dict({"a": 1}, a=2)' '{''a'': 2}' 'dict([("a", 1)])' '{''a'': 1}' )
]

{ #category : 'tests' }
JinjaGlobalTest >> testLipsum [

	self assertExpressions: #( 'lipsum(2, false) | length > 100' 'True' 'lipsum(1) is escaped' 'True' '"<p>" in lipsum(1)'
	   'True' )
]
