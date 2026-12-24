"
I choose the loader by the first part of the name of a template, up to a delimiter, and give it the rest.

```smalltalk
| mails environment |
mails := JinjaDictionaryLoader on: { 'hello' -> 'Dear {{ name }}' } asDictionary.
environment := JinjaEnvironment new loader: (JinjaPrefixLoader on: { 'mail' -> mails } asDictionary).
(environment templateNamed: 'mail/hello') render: { 'name' -> 'Ada' } asDictionary
	""'Dear Ada'""
```
"
Class {
	#name : 'JinjaPrefixLoader',
	#superclass : 'JinjaLoader',
	#instVars : [
		'loaders',
		'delimiter'
	],
	#category : 'Jinja-Loading',
	#package : 'Jinja',
	#tag : 'Loading'
}

{ #category : 'instance creation' }
JinjaPrefixLoader class >> on: aDictionary [
	"The keys are the first parts of the names, and the values the loaders for the rest."

	^ self on: aDictionary delimiter: '/'
]

{ #category : 'instance creation' }
JinjaPrefixLoader class >> on: aDictionary delimiter: aString [

	^ self new setLoaders: aDictionary delimiter: aString
]

{ #category : 'initialization' }
JinjaPrefixLoader >> setLoaders: aDictionary delimiter: aString [

	loaders := aDictionary.
	delimiter := aString
]

{ #category : 'accessing' }
JinjaPrefixLoader >> sourceNamed: aString [

	| index loader |
	index := aString findString: delimiter.
	index = 0 ifTrue: [ ^ self failToFind: aString ].
	loader := loaders at: (aString first: index - 1) ifAbsent: [ ^ self failToFind: aString ].
	^ [ loader sourceNamed: (aString allButFirst: index + delimiter size - 1) ]
		  on: JinjaTemplateNotFound
		  do: [ self failToFind: aString ]
]

{ #category : 'accessing' }
JinjaPrefixLoader >> templateNames [

	^ (loaders associations
		   flatCollect: [ :loader | loader value templateNames collect: [ :each | loader key , delimiter , each ] ]
		   as: Array) sort
]
