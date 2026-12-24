"
I am the source of a template, as a loader found it. I can say whether it is still the same.

```smalltalk
(JinjaSource text: 'Hello' path: nil isCurrent: [ true ]) text. ""'Hello'""
```
"
Class {
	#name : 'JinjaSource',
	#superclass : 'Object',
	#instVars : [
		'text',
		'path',
		'currentBlock'
	],
	#category : 'Jinja-Loading',
	#package : 'Jinja',
	#tag : 'Loading'
}

{ #category : 'instance creation' }
JinjaSource class >> text: aString path: aPathOrNil isCurrent: aBlock [
	"The block says whether the source is still the same. The path is a file, or nil."

	^ self new setText: aString path: aPathOrNil currentBlock: aBlock
]

{ #category : 'testing' }
JinjaSource >> isCurrent [

	^ currentBlock value
]

{ #category : 'accessing' }
JinjaSource >> path [
	"Answer the file that I come from, or nil."

	^ path
]

{ #category : 'initialization' }
JinjaSource >> setText: aString path: aPathOrNil currentBlock: aBlock [

	text := aString.
	path := aPathOrNil.
	currentBlock := aBlock
]

{ #category : 'accessing' }
JinjaSource >> text [

	^ text
]
