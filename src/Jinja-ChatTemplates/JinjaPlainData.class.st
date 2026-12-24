"
I copy what a program gives to a chat template into the types of JSON, so that a template never gets an object of the program.

```smalltalk
JinjaPlainData from: { 1/2. #ada. Date today }
	""#(0.5 'ada' '<Date>')""
```
"
Class {
	#name : 'JinjaPlainData',
	#superclass : 'Object',
	#category : 'Jinja-ChatTemplates-Conversations',
	#package : 'Jinja-ChatTemplates',
	#tag : 'Conversations'
}

{ #category : 'converting' }
JinjaPlainData class >> dictionariesFrom: aCollection ifNone: aBlock [
	"Answer an array of dictionaries. The block says what to do with an element that is none."

	^ aCollection asArray collect: [ :each |
			  | value |
			  value := self from: each.
			  value jinjaType isMapping
				  ifTrue: [ value ]
				  ifFalse: [ aBlock cull: each ] ]
]

{ #category : 'converting' }
JinjaPlainData class >> dictionaryFrom: associations [

	| dictionary |
	dictionary := JinjaDict new.
	associations do: [ :each | dictionary at: (self from: each key) put: (self from: each value) ].
	^ dictionary
]

{ #category : 'converting' }
JinjaPlainData class >> from: anObject [
	"Answer a copy made of what JSON knows. A value that has no place there becomes its type between brackets, so a template can only see that it is there."

	| value type |
	value := anObject asJinjaValue.
	type := value jinjaType.
	(value isNil or: [ type isNumeric ]) ifTrue: [ ^ value ].
	type isText ifTrue: [ ^ value asString ].
	type isMapping ifTrue: [ ^ self dictionaryFrom: value associations ].
	type isJsonArray ifFalse: [ ^ '<' , (type nameOf: value) , '>' ].
	(value isNotEmpty and: [ value allSatisfy: [ :each | each isKindOf: Association ] ]) ifTrue: [ ^ self dictionaryFrom: value ].
	^ value collect: [ :each | self from: each ]
]
