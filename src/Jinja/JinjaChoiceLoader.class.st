"
I ask several loaders, and take the first template that one of them finds.

```smalltalk
| own shared environment |
own := JinjaDictionaryLoader on: { 'a' -> 'mine' } asDictionary.
shared := JinjaDictionaryLoader on: { 'a' -> 'theirs'. 'b' -> 'shared' } asDictionary.
environment := JinjaEnvironment new loader: (JinjaChoiceLoader on: { own. shared }).
(environment templateNamed: 'a') render , (environment templateNamed: 'b') render
	""'mineshared'""
```
"
Class {
	#name : 'JinjaChoiceLoader',
	#superclass : 'JinjaLoader',
	#instVars : [
		'loaders'
	],
	#category : 'Jinja-Loading',
	#package : 'Jinja',
	#tag : 'Loading'
}

{ #category : 'instance creation' }
JinjaChoiceLoader class >> on: aCollection [

	^ self new setLoaders: aCollection
]

{ #category : 'initialization' }
JinjaChoiceLoader >> setLoaders: aCollection [

	loaders := aCollection
]

{ #category : 'accessing' }
JinjaChoiceLoader >> sourceNamed: aString [

	loaders do: [ :each |
			[ ^ each sourceNamed: aString ]
				on: JinjaTemplateNotFound
				do: [ :error | error return ] ].
	^ self failToFind: aString
]

{ #category : 'accessing' }
JinjaChoiceLoader >> templateNames [

	^ (loaders flatCollect: [ :each | each templateNames ]) asSet asArray sort
]
