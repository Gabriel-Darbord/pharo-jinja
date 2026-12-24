"
I hold the variables of one run of a `JinjaRoutine`, by index. `outer` is the frame of the routine around, for a macro or a recursive loop. A place without a value holds `JinjaMissing`.

`loopVariables` and `blockVariables` are what the template set in a loop or a block. Only functions that ask for the context see them. `parentTemplate` is set once the template extends another one. `call` is the node of the call that runs at this moment: it says which of these variables a function may see.
"
Class {
	#name : 'JinjaFrame',
	#superclass : 'Object',
	#type : 'variable',
	#instVars : [
		'run',
		'context',
		'outer',
		'loopVariables',
		'blockVariables',
		'parentTemplate',
		'call'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'accessing' }
JinjaFrame >> blockVariables [

	^ blockVariables
]

{ #category : 'accessing' }
JinjaFrame >> blockVariables: anObject [

	blockVariables := anObject
]

{ #category : 'accessing' }
JinjaFrame >> call [
	"Answer the call that runs, when it sees more than the context."

	^ call
]

{ #category : 'accessing' }
JinjaFrame >> call: aCallNodeOrNil [

	call := aCallNodeOrNil
]

{ #category : 'accessing' }
JinjaFrame >> callContext [
	"Answer the context for a function that asks for it. It also has what the loop or the block around the call has set."

	| found |
	found := context.
	call ifNil: [ ^ found ].
	(call seesLoop and: [ loopVariables isNotNil ]) ifTrue: [ found := found derivedWith: loopVariables ].
	(call seesBlock and: [ blockVariables isNotNil ]) ifTrue: [ found := found derivedWith: blockVariables ].
	^ found
]

{ #category : 'accessing' }
JinjaFrame >> clear: indexes [
	"The scope that has these variables ends."

	1 to: indexes size do: [ :each | self at: (indexes at: each) put: JinjaMissing ]
]

{ #category : 'accessing' }
JinjaFrame >> context [

	^ context
]

{ #category : 'accessing' }
JinjaFrame >> context: anObject [

	context := anObject
]

{ #category : 'accessing' }
JinjaFrame >> escapes [

	^ context escaping isActive
]

{ #category : 'accessing' }
JinjaFrame >> escaping [

	^ context escaping
]

{ #category : 'enumerating' }
JinjaFrame >> loadAll: loads [

	1 to: loads size do: [ :each | (loads at: each) loadIn: self ]
]

{ #category : 'accessing' }
JinjaFrame >> loopVariables [

	^ loopVariables
]

{ #category : 'accessing' }
JinjaFrame >> loopVariables: anObject [

	loopVariables := anObject
]

{ #category : 'accessing' }
JinjaFrame >> noteBlockVariable: aString value: anObject [

	(blockVariables ifNil: [ blockVariables := JinjaNameDictionary new ]) at: aString put: anObject
]

{ #category : 'accessing' }
JinjaFrame >> noteLoopVariable: aString value: anObject [

	(loopVariables ifNil: [ loopVariables := JinjaNameDictionary new ]) at: aString put: anObject
]

{ #category : 'accessing' }
JinjaFrame >> outer [

	^ outer
]

{ #category : 'accessing' }
JinjaFrame >> outer: aFrameOrNil [

	outer := aFrameOrNil
]

{ #category : 'accessing' }
JinjaFrame >> outward: anInteger [
	"Answer the frame that is so many steps out."

	| frame |
	frame := self.
	anInteger timesRepeat: [ frame := frame outer ].
	^ frame
]

{ #category : 'accessing' }
JinjaFrame >> parentTemplate [

	^ parentTemplate
]

{ #category : 'accessing' }
JinjaFrame >> parentTemplate: anObject [

	parentTemplate := anObject
]

{ #category : 'accessing' }
JinjaFrame >> root [

	| frame |
	frame := self.
	[ frame outer isNil ] whileFalse: [ frame := frame outer ].
	^ frame
]

{ #category : 'accessing' }
JinjaFrame >> run [

	^ run
]

{ #category : 'accessing' }
JinjaFrame >> run: anObject [

	run := anObject
]

{ #category : 'enumerating' }
JinjaFrame >> runAll: nodes [
	"Run the nodes until one says to leave the loop around, and answer what it says, or nil."

	1 to: nodes size do: [ :each | ((nodes at: each) runIn: self) ifNotNil: [ :signal | ^ signal ] ].
	^ nil
]

{ #category : 'accessing' }
JinjaFrame >> valuesOf: variableNodes [
	"Answer a dictionary from the names of the variables to their values. Those without a value are not in it."

	| values |
	values := JinjaNameDictionary new.
	variableNodes do: [ :each |
			| value |
			value := each storedValueIn: self.
			value == JinjaMissing ifFalse: [ values at: each name put: value ] ].
	^ values
]
