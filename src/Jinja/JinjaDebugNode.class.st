"
I am the value of `{% debug %}`: a text with the variables that the template sees, and the names of the filters and tests.
"
Class {
	#name : 'JinjaDebugNode',
	#superclass : 'JinjaExpressionNode',
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaDebugNode >> bindIn: aScope [

	^ self
]

{ #category : 'evaluating' }
JinjaDebugNode >> valueIn: aFrame [

	| environment values |
	environment := aFrame run environment.
	values := JinjaDict new.
	values
		at: 'context' put: (JinjaDict withAll: aFrame context allVariables associations);
		at: 'filters' put: (JinjaList withAll: environment filters keys sorted);
		at: 'tests' put: (JinjaList withAll: environment tests keys sorted).
	^ (JinjaPrettyPrinter in: aFrame run) textOf: values
]
