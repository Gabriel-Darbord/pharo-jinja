"
I am `{% macro field(name, size=20) %}...{% endmacro %}`.
"
Class {
	#name : 'JinjaMacroNode',
	#superclass : 'JinjaCallableNode',
	#instVars : [
		'name',
		'index',
		'publication'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaMacroNode >> bindIn: aScope [

	index := aScope indexOf: name.
	publication := (aScope isTopLevel
		                ifTrue: [ JinjaPublication ]
		                ifFalse: [ JinjaNoPublication ]) of: { name } in: aScope.
	self bindBodyIn: aScope.
	^ { self }
]

{ #category : 'enumerating' }
JinjaMacroNode >> childrenDo: aBlock [

	arguments do: aBlock.
	defaults do: aBlock.
	body do: aBlock
]

{ #category : 'binding' }
JinjaMacroNode >> gatherIn: aSymbols [

	aSymbols store: name
]

{ #category : 'accessing' }
JinjaMacroNode >> name [

	^ name
]

{ #category : 'accessing' }
JinjaMacroNode >> name: aString [

	name := aString
]

{ #category : 'running' }
JinjaMacroNode >> runIn: aFrame [

	aFrame at: index put: (JinjaMacro of: self in: aFrame).
	publication publishFrom: aFrame.
	^ nil
]
