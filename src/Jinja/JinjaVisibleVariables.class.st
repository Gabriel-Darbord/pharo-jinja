"
I know all variables that have been set in a scope and in the scopes around it, for an `include`, an `import` or a block that sees them.

I hold only those of one scope, and find the others through `outer`, which is the same object for all scopes inside. So many scopes and many names together take no more room than each of them alone. `distance` says how many frames out the variables of `outer` are.
"
Class {
	#name : 'JinjaVisibleVariables',
	#superclass : 'Object',
	#instVars : [
		'variables',
		'outer',
		'distance',
		'routine'
	],
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'instance creation' }
JinjaVisibleVariables class >> of: variables in: aRoutine outer: anObjectOrNil [
	"A scope that sets nothing sees what the scope around it sees."

	(variables isEmpty and: [ anObjectOrNil isNotNil and: [ anObjectOrNil routine == aRoutine ] ]) ifTrue: [ ^ anObjectOrNil ].
	^ self new setVariables: variables routine: aRoutine outer: anObjectOrNil
]

{ #category : 'private' }
JinjaVisibleVariables >> addValuesIn: aFrame to: aDictionary [
	"A variable of mine hides the one around with the same name, also when mine has no value."

	outer ifNotNil: [ outer addValuesIn: (aFrame outward: distance) to: aDictionary ].
	variables do: [ :each |
			| value |
			value := aFrame at: each index.
			value == JinjaMissing
				ifTrue: [ aDictionary removeKey: each name ifAbsent: [ ] ]
				ifFalse: [ aDictionary at: each name put: value ] ]
]

{ #category : 'accessing' }
JinjaVisibleVariables >> routine [

	^ routine
]

{ #category : 'initialization' }
JinjaVisibleVariables >> setVariables: aCollection routine: aRoutine outer: anObjectOrNil [

	variables := aCollection.
	routine := aRoutine.
	outer := anObjectOrNil.
	distance := outer ifNotNil: [ outer routine distanceFrom: aRoutine ]
]

{ #category : 'running' }
JinjaVisibleVariables >> valuesIn: aFrame [
	"Answer a dictionary from the names of the variables to their values. Those without a value are not in it."

	| values |
	values := JinjaNameDictionary new.
	self addValuesIn: aFrame to: values.
	^ values
]
