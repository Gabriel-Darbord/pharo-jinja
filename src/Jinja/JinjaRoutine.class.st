"
I am a part of a template that runs with variables of its own: the template itself, a block, a macro, a recursive loop, or the condition of a loop. In Jinja, each one is a Python function.

While the template is prepared, I give a place to each variable. While it is rendered, I make the `JinjaFrame` with these places, and I run `body` in it. `parent` is the routine around me, whose variables I can read.
"
Class {
	#name : 'JinjaRoutine',
	#superclass : 'Object',
	#instVars : [
		'name',
		'parent',
		'variables',
		'loads',
		'body',
		'selfIndex',
		'superIndex',
		'frameSize',
		'template'
	],
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'instance creation' }
JinjaRoutine class >> named: aStringOrNil in: aRoutineOrNil [

	^ self new setName: aStringOrNil parent: aRoutineOrNil
]

{ #category : 'accessing' }
JinjaRoutine >> body [

	^ body
]

{ #category : 'accessing' }
JinjaRoutine >> body: anObject [

	body := anObject
]

{ #category : 'accessing' }
JinjaRoutine >> distanceFrom: aRoutine [
	"Answer how many frames out I am for code in the routine."

	| distance current |
	distance := 0.
	current := aRoutine.
	[ current == self ] whileFalse: [
			distance := distance + 1.
			current := current parent ].
	^ distance
]

{ #category : 'running' }
JinjaRoutine >> frameIn: aRun context: aContext outer: aFrameOrNil [

	| frame |
	frameSize ifNil: [ frameSize := self size ].
	frame := (JinjaFrame new: frameSize)
		         run: aRun;
		         context: aContext;
		         outer: aFrameOrNil;
		         yourself.
	1 to: frameSize do: [ :each | frame at: each put: JinjaMissing ].
	^ frame
]

{ #category : 'accessing' }
JinjaRoutine >> loads [

	^ loads
]

{ #category : 'accessing' }
JinjaRoutine >> loads: anObject [

	loads := anObject
]

{ #category : 'accessing' }
JinjaRoutine >> name [

	^ name
]

{ #category : 'accessing' }
JinjaRoutine >> name: anObject [

	name := anObject
]

{ #category : 'accessing' }
JinjaRoutine >> parent [

	^ parent
]

{ #category : 'running' }
JinjaRoutine >> runIn: aFrame [
	"Run a template or a block."

	selfIndex ifNotNil: [ aFrame at: selfIndex put: (JinjaTemplateReference on: aFrame context) ].
	superIndex ifNotNil: [ aFrame at: superIndex put: (aFrame context superOf: self) ].
	aFrame loadAll: loads.
	aFrame runAll: body.
	aFrame parentTemplate ifNotNil: [ :parentTemplate | aFrame run perform: parentTemplate root context: aFrame context outer: nil ]
]

{ #category : 'accessing' }
JinjaRoutine >> selfIndex [

	^ selfIndex
]

{ #category : 'accessing' }
JinjaRoutine >> selfIndex: anObject [

	selfIndex := anObject
]

{ #category : 'initialization' }
JinjaRoutine >> setName: aStringOrNil parent: aRoutineOrNil [

	name := aStringOrNil.
	parent := aRoutineOrNil.
	variables := Dictionary new.
	loads := #(  ).
	body := #(  )
]

{ #category : 'accessing' }
JinjaRoutine >> size [
	"Answer how many variables a frame of mine has."

	^ variables sum: [ :each | each size ]
]

{ #category : 'accessing' }
JinjaRoutine >> superIndex [

	^ superIndex
]

{ #category : 'accessing' }
JinjaRoutine >> superIndex: anObject [

	superIndex := anObject
]

{ #category : 'accessing' }
JinjaRoutine >> template [

	^ template
]

{ #category : 'accessing' }
JinjaRoutine >> template: anObject [

	template := anObject
]

{ #category : 'binding' }
JinjaRoutine >> variableNamed: aString level: anInteger [
	"Answer the place of the name at this level of scopes, and make it when it is new."

	^ (variables at: anInteger ifAbsentPut: [ JinjaNameDictionary new ])
		  at: aString
		  ifAbsentPut: [ JinjaVariable name: aString routine: self index: self size + 1 ]
]

{ #category : 'accessing' }
JinjaRoutine >> variables [

	^ (variables values flatCollect: [ :each | each values ]) sorted: #index ascending
]
