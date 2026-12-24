"
I am a mark in the source of a template that starts something: `{{`, `{%`, `{#`, or a whole `{% raw %}`.

I know where I start and stop, and the minus or plus that says what becomes of the space before me. JinjaLexer makes me.
"
Class {
	#name : 'JinjaMark',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'start',
		'stop',
		'sign'
	],
	#category : 'Jinja-Reading',
	#package : 'Jinja',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
JinjaMark class >> kind: aSymbol start: anIndex stop: anotherIndex sign: aCharacterOrNil [

	^ self new
		  kind: aSymbol
		  start: anIndex
		  stop: anotherIndex
		  sign: aCharacterOrNil
]

{ #category : 'accessing' }
JinjaMark >> kind [

	^ kind
]

{ #category : 'accessing' }
JinjaMark >> kind: aSymbol start: anIndex stop: anotherIndex sign: aCharacterOrNil [

	kind := aSymbol.
	start := anIndex.
	stop := anotherIndex.
	sign := aCharacterOrNil
]

{ #category : 'accessing' }
JinjaMark >> sign [

	^ sign
]

{ #category : 'accessing' }
JinjaMark >> start [

	^ start
]

{ #category : 'accessing' }
JinjaMark >> stop [

	^ stop
]
