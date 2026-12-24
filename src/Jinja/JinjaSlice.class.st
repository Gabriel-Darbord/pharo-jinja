"
I am what stands between the brackets of `list[1:5:2]`. A template never has me as a value. I am only printed, in the text of an error or of an undefined value.
"
Class {
	#name : 'JinjaSlice',
	#superclass : 'JinjaObject',
	#instVars : [
		'start',
		'stop',
		'step'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaSlice class >> from: start to: stop by: step [

	^ self new setStart: start stop: stop step: step
]

{ #category : 'template' }
JinjaSlice >> printTemplateOn: aStream in: aRun [

	aStream nextPutAll: 'slice('.
	aRun print: start on: aStream.
	aStream nextPutAll: ', '.
	aRun print: stop on: aStream.
	aStream nextPutAll: ', '.
	aRun print: step on: aStream.
	aStream nextPut: $)
]

{ #category : 'accessing' }
JinjaSlice >> pythonName [

	^ 'slice'
]

{ #category : 'initialization' }
JinjaSlice >> setStart: aValue stop: anotherValue step: aStep [

	start := aValue.
	stop := anotherValue.
	step := aStep
]
