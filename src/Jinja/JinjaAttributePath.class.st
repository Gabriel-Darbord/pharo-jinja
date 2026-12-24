"
I find the value that a filter sorts, groups or joins by: `""author.name""` is the name of the author of an element, and `""tags.0""` its first tag. Without a path I answer the element itself.
"
Class {
	#name : 'JinjaAttributePath',
	#superclass : 'Object',
	#instVars : [
		'run',
		'parts',
		'default',
		'foldsCase'
	],
	#category : 'Jinja-Filters',
	#package : 'Jinja',
	#tag : 'Filters'
}

{ #category : 'instance creation' }
JinjaAttributePath class >> allFrom: aValue in: aRun [
	"Answer the paths of a string that has several with commas between them."

	aValue jinjaType isText ifFalse: [ ^ { (self from: aValue in: aRun) } ].
	^ (JinjaText split: (aRun textOf: aValue) by: ',' limit: -1) asArray collect: [ :each | self from: each in: aRun ]
]

{ #category : 'instance creation' }
JinjaAttributePath class >> from: aValue in: aRun [
	"The value is a string with dots, an index, or nil."

	^ self new setPath: aValue run: aRun
]

{ #category : 'accessing' }
JinjaAttributePath >> default: aValue [
	"Use the value where there is no attribute."

	default := aValue
]

{ #category : 'accessing' }
JinjaAttributePath >> foldsCase: aBoolean [
	"Say whether large and small letters are the same."

	foldsCase := aBoolean
]

{ #category : 'private' }
JinjaAttributePath >> partsOf: aValue [

	aValue ifNil: [ ^ #(  ) ].
	aValue jinjaType isText ifFalse: [ ^ { aValue } ].
	^ (JinjaText split: (run textOf: aValue) by: '.' limit: -1) asArray collect: [ :each |
			  (each isNotEmpty and: [ each allSatisfy: [ :character | character asInteger < 128 and: [ character isDigit ] ] ])
				  ifTrue: [ each asInteger ]
				  ifFalse: [ each ] ]
]

{ #category : 'initialization' }
JinjaAttributePath >> setPath: aValue run: aRun [

	run := aRun.
	foldsCase := false.
	parts := self partsOf: aValue
]

{ #category : 'evaluating' }
JinjaAttributePath >> valueFor: aValue [

	| value |
	value := aValue.
	parts do: [ :each |
			value := run itemOf: value at: each.
			(default isNotNil and: [ value jinjaType isUndefined ]) ifTrue: [ value := default ] ].
	^ (foldsCase and: [ value jinjaType isText ])
		  ifTrue: [ value jinjaType lowercase: value in: run ]
		  ifFalse: [ value ]
]
