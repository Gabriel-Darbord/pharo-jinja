"
I am the place of a name in the frame of a routine. The same name has one place for each level of scopes, so that a loop does not change the variable around it.
"
Class {
	#name : 'JinjaVariable',
	#superclass : 'Object',
	#instVars : [
		'name',
		'routine',
		'index'
	],
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'instance creation' }
JinjaVariable class >> name: aString routine: aRoutine index: anInteger [

	^ self new setName: aString routine: aRoutine index: anInteger
]

{ #category : 'accessing' }
JinjaVariable >> distanceFrom: aRoutine [
	"Answer how many frames out I am for code in the routine."

	| distance current |
	distance := 0.
	current := aRoutine.
	[ current == routine ] whileFalse: [
			distance := distance + 1.
			current := current parent ].
	^ distance
]

{ #category : 'accessing' }
JinjaVariable >> index [

	^ index
]

{ #category : 'accessing' }
JinjaVariable >> name [

	^ name
]

{ #category : 'printing' }
JinjaVariable >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: name;
		nextPutAll: ' at ';
		print: index;
		nextPut: $)
]

{ #category : 'accessing' }
JinjaVariable >> routine [

	^ routine
]

{ #category : 'initialization' }
JinjaVariable >> setName: aString routine: aRoutine index: anInteger [

	name := aString.
	routine := aRoutine.
	index := anInteger
]
