"
I keep the errors that are found while an expression is prepared, until it is known which one counts, and whether any does.

Jinja first tries to compute the expression, and only then looks whether its filters and tests exist. So an error in what is computed goes before a filter that is not there, wherever the two stand. And when the whole expression has a value without the part that is wrong, as in `{{ 1 or ({[1]: 2} | length) }}`, there is no error at all.
"
Class {
	#name : 'JinjaFaults',
	#superclass : 'Object',
	#instVars : [
		'computed',
		'unknown'
	],
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'accessing' }
JinjaFaults >> first [
	"Answer the error that Python finds first, or nil."

	^ computed ifNil: [ unknown ]
]

{ #category : 'adding' }
JinjaFaults >> noteComputed: anError [
	"The error came from what Jinja computes."

	computed ifNil: [ computed := anError ]
]

{ #category : 'adding' }
JinjaFaults >> noteUnknown: anError [
	"There is no such filter or test."

	unknown ifNil: [ unknown := anError ]
]
