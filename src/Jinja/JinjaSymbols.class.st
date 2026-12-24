"
I know the names of one scope of a template: which ones it sets, which ones it only reads, and where each one gets its value when the scope begins.

I follow `jinja2.idtracking.Symbols`, because the rules of Jinja are particular: a name that is set in a loop starts with the value from outside, and that value comes back after the loop.
"
Class {
	#name : 'JinjaSymbols',
	#superclass : 'Object',
	#instVars : [
		'parent',
		'routine',
		'level',
		'variables',
		'loads',
		'stores'
	],
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'instance creation' }
JinjaSymbols class >> in: aRoutine [

	^ self new setParent: nil routine: aRoutine level: 0
]

{ #category : 'private' }
JinjaSymbols >> addAllOf: aBranch [

	variables addAll: aBranch ownVariables.
	loads addAll: aBranch ownLoads.
	stores addAll: aBranch stores
]

{ #category : 'adding' }
JinjaSymbols >> at: aVariable load: aLoad [

	aLoad index: aVariable index.
	loads at: aVariable put: aLoad
]

{ #category : 'private' }
JinjaSymbols >> copyOf: aVariable [

	^ JinjaCopyLoad new source: aVariable from: routine
]

{ #category : 'adding' }
JinjaSymbols >> declare: aString [
	"The scope gets the name as a parameter. Answer its variable."

	stores add: aString.
	^ self define: aString load: JinjaParameterLoad new
]

{ #category : 'adding' }
JinjaSymbols >> define: aString load: aLoad [

	| variable |
	variable := routine variableNamed: aString level: level.
	variables at: aString put: variable.
	self at: variable load: aLoad.
	^ variable
]

{ #category : 'accessing' }
JinjaSymbols >> indexes [
	"Answer the places of all variables of this scope."

	^ loads keys collect: [ :each | each index ] as: Array
]

{ #category : 'accessing' }
JinjaSymbols >> innerIn: aRoutine [

	^ self class new setParent: self routine: aRoutine level: level + 1
]

{ #category : 'accessing' }
JinjaSymbols >> level [

	^ level
]

{ #category : 'adding' }
JinjaSymbols >> load: aString [
	"The scope reads the name."

	(self variableNamed: aString) ifNil: [ self define: aString load: (JinjaContextLoad new name: aString) ]
]

{ #category : 'accessing' }
JinjaSymbols >> loadOf: aVariable [

	^ loads at: aVariable ifAbsent: [ parent ifNotNil: [ parent loadOf: aVariable ] ]
]

{ #category : 'accessing' }
JinjaSymbols >> loads [
	"Answer what a frame has to do when the scope begins."

	^ (loads values reject: [ :each | each isParameter ]) asArray
]

{ #category : 'adding' }
JinjaSymbols >> merge: branches [
	"The branches are copies of me, for the parts of a condition. A name that only some of them set keeps its value from outside in the others."

	| new |
	new := (branches flatCollect: [ :each | each stores ] as: Set) difference: stores.
	branches do: [ :each | self addAllOf: each ].
	new do: [ :each |
			| outer |
			outer := parent ifNotNil: [ parent variableNamed: each ].
			self at: (self variableNamed: each) load: (outer ifNil: [ JinjaContextLoad new name: each ] ifNotNil: [ self copyOf: outer ]) ]
]

{ #category : 'private' }
JinjaSymbols >> ownLoads [

	^ loads
]

{ #category : 'private' }
JinjaSymbols >> ownVariables [

	^ variables
]

{ #category : 'accessing' }
JinjaSymbols >> parent [

	^ parent
]

{ #category : 'copying' }
JinjaSymbols >> postCopy [

	super postCopy.
	variables := variables copy.
	loads := loads copy.
	stores := stores copy
]

{ #category : 'accessing' }
JinjaSymbols >> routine [

	^ routine
]

{ #category : 'initialization' }
JinjaSymbols >> setParent: aSymbolsOrNil routine: aRoutine level: anInteger [

	parent := aSymbolsOrNil.
	routine := aRoutine.
	level := anInteger.
	variables := Dictionary new.
	loads := OrderedDictionary new.
	stores := Set new
]

{ #category : 'adding' }
JinjaSymbols >> store: aString [
	"The scope sets the name."

	stores add: aString.
	(variables includesKey: aString) ifTrue: [ ^ self ].
	self
		define: aString
		load:
		((parent ifNotNil: [ parent variableNamed: aString ]) ifNil: [ JinjaEmptyLoad new ] ifNotNil: [ :outer | self copyOf: outer ])
]

{ #category : 'accessing' }
JinjaSymbols >> storedVariables [
	"Answer all variables that have been set, here or in the scopes around, by name."

	| found current |
	found := OrderedDictionary new.
	current := self.
	[ current isNotNil ] whileTrue: [
			current stores sorted do: [ :each | found at: each ifAbsentPut: [ self variableNamed: each ] ].
			current := current parent ].
	^ found
]

{ #category : 'accessing' }
JinjaSymbols >> stores [

	^ stores
]

{ #category : 'accessing' }
JinjaSymbols >> variableNamed: aString [
	"Answer the variable, or nil when no scope has it."

	^ variables at: aString ifAbsent: [ parent ifNotNil: [ parent variableNamed: aString ] ]
]
