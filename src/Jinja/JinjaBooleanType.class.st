"
I am `bool`. For Python, `True` is a kind of 1 and `False` a kind of 0.
"
Class {
	#name : 'JinjaBooleanType',
	#superclass : 'JinjaIntegerType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'testing' }
JinjaBooleanType >> isTrue: aValue in: aRun [

	^ aValue
]

{ #category : 'accessing' }
JinjaBooleanType >> name [

	^ 'bool'
]

{ #category : 'accessing' }
JinjaBooleanType >> numberFrom: aValue [

	^ aValue
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'printing' }
JinjaBooleanType >> textOf: aValue in: aRun [

	^ aValue
		  ifTrue: [ 'True' ]
		  ifFalse: [ 'False' ]
]
