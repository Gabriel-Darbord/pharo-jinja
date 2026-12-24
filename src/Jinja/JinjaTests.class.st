"
I hold the tests of Jinja 3.1.6, which come after the word `is`. Each one is a method whose pragma has the name and the arguments that a template uses.

```smalltalk
(JinjaTemplate fromString: '{{ 9 is divisibleby 3 }} {{ nothing is defined }}') render.
	""'True False'""
```
"
Class {
	#name : 'JinjaTests',
	#superclass : 'JinjaCallables',
	#category : 'Jinja-Filters',
	#package : 'Jinja',
	#tag : 'Filters'
}

{ #category : 'comparing' }
JinjaTests >> is: aValue atLeast: anotherValue [

	<jinjaTest: '>=' arguments: #( a b #/ )>
	<jinjaTest: 'ge' arguments: #( a b #/ )>
	^ run is: aValue related: #'>=' to: anotherValue
]

{ #category : 'comparing' }
JinjaTests >> is: aValue atMost: anotherValue [

	<jinjaTest: '<=' arguments: #( a b #/ )>
	<jinjaTest: 'le' arguments: #( a b #/ )>
	^ run is: aValue related: #'<=' to: anotherValue
]

{ #category : 'numbers' }
JinjaTests >> is: aValue divisibleBy: anotherValue [

	<jinjaTest: 'divisibleby' arguments: #( value num )>
	^ run does: (run compute: #% of: aValue with: anotherValue) equal: 0
]

{ #category : 'comparing' }
JinjaTests >> is: aValue equalTo: anotherValue [

	<jinjaTest: '==' arguments: #( a b #/ )>
	<jinjaTest: 'eq' arguments: #( a b #/ )>
	<jinjaTest: 'equalto' arguments: #( a b #/ )>
	^ run does: aValue equal: anotherValue
]

{ #category : 'comparing' }
JinjaTests >> is: aValue greaterThan: anotherValue [

	<jinjaTest: '>' arguments: #( a b #/ )>
	<jinjaTest: 'gt' arguments: #( a b #/ )>
	<jinjaTest: 'greaterthan' arguments: #( a b #/ )>
	^ run is: aValue related: #> to: anotherValue
]

{ #category : 'comparing' }
JinjaTests >> is: aValue in: anotherValue [

	<jinjaTest: 'in' arguments: #( value seq )>
	^ run does: anotherValue contain: aValue
]

{ #category : 'comparing' }
JinjaTests >> is: aValue lessThan: anotherValue [

	<jinjaTest: '<' arguments: #( a b #/ )>
	<jinjaTest: 'lt' arguments: #( a b #/ )>
	<jinjaTest: 'lessthan' arguments: #( a b #/ )>
	^ run is: aValue related: #< to: anotherValue
]

{ #category : 'comparing' }
JinjaTests >> is: aValue notEqualTo: anotherValue [

	<jinjaTest: '!=' arguments: #( a b #/ )>
	<jinjaTest: 'ne' arguments: #( a b #/ )>
	^ (run does: aValue equal: anotherValue) not
]

{ #category : 'comparing' }
JinjaTests >> is: aValue sameAs: anotherValue [
	"Two equal numbers or strings are the same object here. Whether they are in Python depends on how each was made."

	<jinjaTest: 'sameas' arguments: #( value other )>
	| type |
	aValue == anotherValue ifTrue: [ ^ true ].
	type := aValue jinjaType.
	^ type == anotherValue jinjaType and: [ (type isText or: [ type isNumeric ]) and: [ run does: aValue equal: anotherValue ] ]
]

{ #category : 'types' }
JinjaTests >> isBoolean: aValue [

	<jinjaTest: 'boolean' arguments: #( value )>
	^ aValue == true or: [ aValue == false ]
]

{ #category : 'types' }
JinjaTests >> isCallable: aValue [

	<jinjaTest: 'callable' arguments: #( object #/ )>
	^ aValue jinjaType isCallable: aValue
]

{ #category : 'types' }
JinjaTests >> isDefined: aValue [

	<jinjaTest: 'defined' arguments: #( value )>
	^ aValue jinjaType isUndefined not
]

{ #category : 'strings' }
JinjaTests >> isEscaped: aValue [

	<jinjaTest: 'escaped' arguments: #( value )>
	^ run isSafe: aValue
]

{ #category : 'numbers' }
JinjaTests >> isEven: aValue [

	<jinjaTest: 'even' arguments: #( value )>
	^ self is: aValue divisibleBy: 2
]

{ #category : 'types' }
JinjaTests >> isFalse: aValue [

	<jinjaTest: 'false' arguments: #( value )>
	^ aValue == false
]

{ #category : 'names' }
JinjaTests >> isFilter: aValue [

	<jinjaTest: 'filter' arguments: #( value )>
	^ self isName: aValue of: #filters
]

{ #category : 'types' }
JinjaTests >> isFloat: aValue [

	<jinjaTest: 'float' arguments: #( value )>
	^ aValue jinjaType isNumeric and: [ aValue jinjaType isIntegral not ]
]

{ #category : 'types' }
JinjaTests >> isInteger: aValue [

	<jinjaTest: 'integer' arguments: #( value )>
	^ aValue jinjaType isIntegral and: [ (self isBoolean: aValue) not ]
]

{ #category : 'types' }
JinjaTests >> isIterable: aValue [

	<jinjaTest: 'iterable' arguments: #( value )>
	| type |
	type := aValue jinjaType.
	type isUndefined ifTrue: [ "A strict one fails here." type iteratorOf: aValue in: run ].
	^ type isIterable: aValue
]

{ #category : 'strings' }
JinjaTests >> isLowercase: aValue [

	<jinjaTest: 'lower' arguments: #( value )>
	^ JinjaStringType instance isLowercase: (run textOf: aValue) in: run
]

{ #category : 'types' }
JinjaTests >> isMapping: aValue [

	<jinjaTest: 'mapping' arguments: #( value )>
	^ aValue jinjaType isMapping
]

{ #category : 'names' }
JinjaTests >> isName: aValue of: aKind [

	| type |
	type := aValue jinjaType.
	type keyOf: aValue.
	^ type isText and: [ (context environment functionNamed: (run textOf: aValue) of: aKind) isNotNil ]
]

{ #category : 'types' }
JinjaTests >> isNone: aValue [

	<jinjaTest: 'none' arguments: #( value )>
	^ aValue isNil
]

{ #category : 'types' }
JinjaTests >> isNumber: aValue [

	<jinjaTest: 'number' arguments: #( value )>
	^ aValue jinjaType isNumeric
]

{ #category : 'numbers' }
JinjaTests >> isOdd: aValue [

	<jinjaTest: 'odd' arguments: #( value )>
	^ run does: (run compute: #% of: aValue with: 2) equal: 1
]

{ #category : 'types' }
JinjaTests >> isSequence: aValue [

	<jinjaTest: 'sequence' arguments: #( value )>
	| type |
	type := aValue jinjaType.
	type isUndefined ifTrue: [ "A strict one has no size, and Python takes each error for a no."
			^ [
				  type sizeOf: aValue in: run.
				  true ]
				  on: JinjaUndefinedError
				  do: [ false ] ].
	^ (type isSized: aValue) and: [ type isIndexed: aValue ]
]

{ #category : 'types' }
JinjaTests >> isString: aValue [

	<jinjaTest: 'string' arguments: #( value )>
	^ aValue jinjaType isText
]

{ #category : 'names' }
JinjaTests >> isTest: aValue [

	<jinjaTest: 'test' arguments: #( value )>
	^ self isName: aValue of: #tests
]

{ #category : 'types' }
JinjaTests >> isTrue: aValue [

	<jinjaTest: 'true' arguments: #( value )>
	^ aValue == true
]

{ #category : 'types' }
JinjaTests >> isUndefined: aValue [

	<jinjaTest: 'undefined' arguments: #( value )>
	^ aValue jinjaType isUndefined
]

{ #category : 'strings' }
JinjaTests >> isUppercase: aValue [

	<jinjaTest: 'upper' arguments: #( value )>
	^ JinjaStringType instance isUppercase: (run textOf: aValue) in: run
]
