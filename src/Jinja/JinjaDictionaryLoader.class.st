"
I take the sources from a dictionary.

```smalltalk
| environment |
environment := JinjaEnvironment new loader: (JinjaDictionaryLoader on: { 'a.txt' -> 'Hello {{ name }}' } asDictionary).
(environment templateNamed: 'a.txt') render: { 'name' -> 'Ada' } asDictionary
	""'Hello Ada'""
```
"
Class {
	#name : 'JinjaDictionaryLoader',
	#superclass : 'JinjaLoader',
	#instVars : [
		'sources'
	],
	#category : 'Jinja-Loading',
	#package : 'Jinja',
	#tag : 'Loading'
}

{ #category : 'instance creation' }
JinjaDictionaryLoader class >> on: aDictionary [
	"The keys are the names of the templates, and the values their sources."

	^ self new setSources: aDictionary
]

{ #category : 'initialization' }
JinjaDictionaryLoader >> setSources: aDictionary [

	sources := aDictionary
]

{ #category : 'accessing' }
JinjaDictionaryLoader >> sourceNamed: aString [

	| text |
	text := sources at: aString ifAbsent: [ ^ self failToFind: aString ].
	^ JinjaSource text: text path: nil isCurrent: [ (sources at: aString ifAbsent: [ nil ]) == text ]
]

{ #category : 'accessing' }
JinjaDictionaryLoader >> templateNames [

	^ sources keys asArray sorted
]
