"
I am the numbers from `start` to before `stop`, as `range` of Python answers them. I compute them when they are asked for.

```smalltalk
(JinjaRange from: 0 to: 10 by: 3) asArray ""#(0 3 6 9)""
```
"
Class {
	#name : 'JinjaRange',
	#superclass : 'Object',
	#instVars : [
		'start',
		'stop',
		'step'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'private' }
JinjaRange class >> bound: anIntegerOrNil of: aSize between: lowest and: highest default: anInteger [

	| index |
	index := anIntegerOrNil ifNil: [ ^ anInteger ].
	index < 0 ifTrue: [ index := index + aSize ].
	^ (index max: lowest) min: highest
]

{ #category : 'instance creation' }
JinjaRange class >> from: start to: stop by: step [

	^ self new setStart: start stop: stop step: step
]

{ #category : 'instance creation' }
JinjaRange class >> of: aSize from: startOrNil to: stopOrNil by: stepOrNil [
	"Answer the indexes, from 0, that a slice takes from a sequence of the size."

	| step lowest highest |
	step := stepOrNil ifNil: [ 1 ].
	step = 0 ifTrue: [ JinjaValueError signal: 'slice step cannot be zero' ].
	lowest := step > 0
		          ifTrue: [ 0 ]
		          ifFalse: [ -1 ].
	highest := aSize + lowest.
	^ self
		  from: (self
				   bound: startOrNil
				   of: aSize
				   between: lowest
				   and: highest
				   default: (step > 0
						    ifTrue: [ lowest ]
						    ifFalse: [ highest ]))
		  to: (self
				   bound: stopOrNil
				   of: aSize
				   between: lowest
				   and: highest
				   default: (step > 0
						    ifTrue: [ highest ]
						    ifFalse: [ lowest ]))
		  by: step
]

{ #category : 'converting' }
JinjaRange >> asArray [

	^ (1 to: self size) collect: [ :each | self at: each ]
]

{ #category : 'accessing' }
JinjaRange >> at: anIndex [
	"Answer the number at the index, from 1."

	^ start + ((anIndex - 1) * step)
]

{ #category : 'copying' }
JinjaRange >> copyAt: aRange [
	"Answer the part of me at the indexes, which are from 0."

	^ self class from: (self at: aRange start + 1) to: (self at: aRange stop + 1) by: step * aRange step
]

{ #category : 'enumerating' }
JinjaRange >> do: aBlock [

	1 to: self size do: [ :each | aBlock value: (self at: each) ]
]

{ #category : 'accessing' }
JinjaRange >> indexOf: anInteger [
	"Answer the index, from 1, or 0."

	| distance index |
	distance := anInteger - start.
	distance \\ step = 0 ifFalse: [ ^ 0 ].
	index := distance // step + 1.
	^ (index between: 1 and: self size)
		  ifTrue: [ index ]
		  ifFalse: [ 0 ]
]

{ #category : 'testing' }
JinjaRange >> isEmpty [

	^ self size = 0
]

{ #category : 'testing' }
JinjaRange >> isNotEmpty [

	^ self isEmpty not
]

{ #category : 'accessing' }
JinjaRange >> jinjaType [

	^ JinjaRangeType instance
]

{ #category : 'printing' }
JinjaRange >> printOn: aStream [

	aStream
		nextPutAll: 'range(';
		print: start;
		nextPutAll: ', ';
		print: stop.
	step = 1 ifFalse: [
			aStream
				nextPutAll: ', ';
				print: step ].
	aStream nextPut: $)
]

{ #category : 'initialization' }
JinjaRange >> setStart: anInteger stop: anotherInteger step: aStep [

	start := anInteger.
	stop := anotherInteger.
	step := aStep
]

{ #category : 'accessing' }
JinjaRange >> size [

	^ 0 max: stop - start + step - step sign // step
]

{ #category : 'accessing' }
JinjaRange >> start [

	^ start
]

{ #category : 'accessing' }
JinjaRange >> step [

	^ step
]

{ #category : 'accessing' }
JinjaRange >> stop [

	^ stop
]
