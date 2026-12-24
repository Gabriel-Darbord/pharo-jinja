"
I am the type of `None`, which is `nil`.
"
Class {
	#name : 'JinjaNoneType',
	#superclass : 'JinjaType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'testing' }
JinjaNoneType >> canFold [

	^ true
]

{ #category : 'accessing' }
JinjaNoneType >> describe: aValue [

	^ 'None'
]

{ #category : 'testing' }
JinjaNoneType >> isTrue: aValue in: aRun [

	^ false
]

{ #category : 'accessing' }
JinjaNoneType >> name [

	^ 'NoneType'
]

{ #category : 'printing' }
JinjaNoneType >> print: aValue on: aStream in: aRun [

	aStream nextPutAll: 'None'
]

{ #category : 'printing' }
JinjaNoneType >> textOf: aValue in: aRun [

	^ 'None'
]
