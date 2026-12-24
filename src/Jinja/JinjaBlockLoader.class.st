"
I ask a block for the source of a template. It answers a string, a JinjaSource, or nil when there is no such template.

```smalltalk
| environment |
environment := JinjaEnvironment new loader: (JinjaBlockLoader on: [ :name | 'I am ' , name ]).
(environment templateNamed: 'a.txt') render
	""'I am a.txt'""
```
"
Class {
	#name : 'JinjaBlockLoader',
	#superclass : 'JinjaLoader',
	#instVars : [
		'block'
	],
	#category : 'Jinja-Loading',
	#package : 'Jinja',
	#tag : 'Loading'
}

{ #category : 'instance creation' }
JinjaBlockLoader class >> on: aBlock [

	^ self new setBlock: aBlock
]

{ #category : 'initialization' }
JinjaBlockLoader >> setBlock: aBlock [

	block := aBlock
]

{ #category : 'accessing' }
JinjaBlockLoader >> sourceNamed: aString [
	"A plain string is taken as it is now, for as long as the environment keeps the template."

	| source |
	source := (block value: aString) ifNil: [ ^ self failToFind: aString ].
	^ source isString
		  ifTrue: [ JinjaSource text: source path: nil isCurrent: [ true ] ]
		  ifFalse: [ source ]
]
