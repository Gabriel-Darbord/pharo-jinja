"
I am `a if b else c`.
"
Class {
	#name : 'JinjaConditionalNode',
	#superclass : 'JinjaComputedNode',
	#instVars : [
		'test',
		'consequence',
		'alternative'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaConditionalNode >> alternative [

	^ alternative
]

{ #category : 'accessing' }
JinjaConditionalNode >> alternative: anObject [

	alternative := anObject
]

{ #category : 'binding' }
JinjaConditionalNode >> bindComputedIn: aScope [

	| scope |
	scope := aScope soft.
	test := test bindIn: scope.
	consequence := consequence bindIn: scope.
	alternative ifNotNil: [ alternative := alternative bindIn: scope ].
	test isConstant ifFalse: [ ^ self ].
	(aScope binder isTrue: test) ifTrue: [ ^ consequence ].
	^ alternative ifNil: [ self ]
]

{ #category : 'enumerating' }
JinjaConditionalNode >> childrenDo: aBlock [

	aBlock value: test.
	aBlock value: consequence.
	alternative ifNotNil: [ aBlock value: alternative ]
]

{ #category : 'accessing' }
JinjaConditionalNode >> consequence [

	^ consequence
]

{ #category : 'accessing' }
JinjaConditionalNode >> consequence: anObject [

	consequence := anObject
]

{ #category : 'accessing' }
JinjaConditionalNode >> kindName [

	^ 'condexpr'
]

{ #category : 'accessing' }
JinjaConditionalNode >> test [

	^ test
]

{ #category : 'accessing' }
JinjaConditionalNode >> test: anObject [

	test := anObject
]

{ #category : 'private' }
JinjaConditionalNode >> undefinedIn: aRun [
	"Jinja uses the plain class here, even when the environment has a strict one."

	^ JinjaUndefined hint:
		  ('the inline if-expression on {1} evaluated to false and no else section was defined.' format: { (aRun positionOf: self) })
]

{ #category : 'running' }
JinjaConditionalNode >> valueIn: aFrame [

	(aFrame run isTrue: (test valueIn: aFrame)) ifTrue: [ ^ consequence valueIn: aFrame ].
	^ alternative ifNil: [ self undefinedIn: aFrame run ] ifNotNil: [ alternative valueIn: aFrame ]
]
