"
I know the names of one scope of a template: which ones it sets, which ones it only reads, and where each one gets its value when the scope begins.

I follow `jinja2.idtracking.Symbols`, because the rules of Jinja are particular: a name that is set in a loop starts with the value from outside, and that value comes back after the loop.

Each part of a condition gets a `branch` of me. It knows my names through its `origin`, and holds only what is new, until I `merge:` the branches.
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
		'stores',
		'origin',
		'visibleVariables'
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

{ #category : 'accessing' }
JinjaSymbols >> branch [
	"Answer symbols for a part of a condition."

	^ (self class new setParent: parent routine: routine level: level) setOrigin: self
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

{ #category : 'testing' }
JinjaSymbols >> holds: aString [
	"Answer whether the name has a variable in this scope."

	^ (variables includesKey: aString) or: [ origin isNotNil and: [ origin holds: aString ] ]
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

{ #category : 'testing' }
JinjaSymbols >> isStored: aString [
	"Answer whether this scope sets the name."

	^ (stores includes: aString) or: [ origin isNotNil and: [ origin isStored: aString ] ]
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

	^ loads at: aVariable ifAbsent: [ self outer ifNotNil: [ :outer | outer loadOf: aVariable ] ]
]

{ #category : 'accessing' }
JinjaSymbols >> loads [
	"Answer what a frame has to do when the scope begins."

	^ (loads values reject: [ :each | each isParameter ]) asArray
]

{ #category : 'adding' }
JinjaSymbols >> merge: branches [
	"The branches are the parts of a condition. A name that only some of them set keeps its value from outside in the others."

	| new |
	new := (branches flatCollect: [ :each | each stores ] as: JinjaNameSet) reject: [ :each | self isStored: each ].
	branches do: [ :each | self addAllOf: each ].
	new sorted do: [ :each |
			| outer |
			outer := parent ifNotNil: [ parent variableNamed: each ].
			self at: (self variableNamed: each) load: (outer ifNil: [ JinjaContextLoad new name: each ] ifNotNil: [ self copyOf: outer ]) ]
]

{ #category : 'private' }
JinjaSymbols >> outer [
	"Answer where I look for what I do not hold, or nil."

	^ origin ifNil: [ parent ]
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

{ #category : 'accessing' }
JinjaSymbols >> routine [

	^ routine
]

{ #category : 'initialization' }
JinjaSymbols >> setOrigin: aSymbols [

	origin := aSymbols
]

{ #category : 'initialization' }
JinjaSymbols >> setParent: aSymbolsOrNil routine: aRoutine level: anInteger [

	parent := aSymbolsOrNil.
	routine := aRoutine.
	level := anInteger.
	variables := JinjaNameDictionary new.
	loads := OrderedDictionary new.
	stores := JinjaNameSet new
]

{ #category : 'adding' }
JinjaSymbols >> store: aString [
	"The scope sets the name."

	stores add: aString.
	(self holds: aString) ifTrue: [ ^ self ].
	self
		define: aString
		load:
		((parent ifNotNil: [ parent variableNamed: aString ]) ifNil: [ JinjaEmptyLoad new ] ifNotNil: [ :outer | self copyOf: outer ])
]

{ #category : 'accessing' }
JinjaSymbols >> stores [

	^ stores
]

{ #category : 'accessing' }
JinjaSymbols >> variableNamed: aString [
	"Answer the variable, or nil when no scope has it."

	^ variables at: aString ifAbsent: [ self outer ifNotNil: [ :outer | outer variableNamed: aString ] ]
]

{ #category : 'accessing' }
JinjaSymbols >> visibleVariables [
	"Answer all variables that have been set, here or in the scopes around. By the time somebody asks, all names of the scope are known."

	^ visibleVariables ifNil: [
			  visibleVariables := JinjaVisibleVariables
				                      of: (stores sorted collect: [ :each | self variableNamed: each ])
				                      in: routine
				                      outer: (parent ifNotNil: [ parent visibleVariables ]) ]
]
