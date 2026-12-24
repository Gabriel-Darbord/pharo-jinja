"
I am a key and its value in a `JinjaDict`. I also know what Python compares of the key, my place in the order of the dictionary, and the next entry whose key has the same hash.

```smalltalk
| dictionary |
dictionary := JinjaDict new.
dictionary at: true put: 'one'.
dictionary associations first lookupKey ""1""
```
"
Class {
	#name : 'JinjaDictEntry',
	#superclass : 'Association',
	#instVars : [
		'lookupKey',
		'index',
		'next'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaDictEntry class >> key: aKey value: aValue lookupKey: anotherKey [

	^ (self key: aKey value: aValue) lookupKey: anotherKey
]

{ #category : 'accessing' }
JinjaDictEntry >> chain [
	"Answer me and the entries that come after me."

	| chain each |
	chain := OrderedCollection new.
	each := self.
	[ each isNil ] whileFalse: [
			chain addLast: each.
			each := each next ].
	^ chain
]

{ #category : 'searching' }
JinjaDictEntry >> entryFor: aKey [
	"Answer the entry of the key among me and those that come after me, or nil."

	| each |
	each := self.
	[ each isNil or: [ each isFor: aKey ] ] whileFalse: [ each := each next ].
	^ each
]

{ #category : 'accessing' }
JinjaDictEntry >> index [

	^ index
]

{ #category : 'accessing' }
JinjaDictEntry >> index: anInteger [

	index := anInteger
]

{ #category : 'private' }
JinjaDictEntry >> is: aKey sameAs: anotherKey [
	"A number that is `nan` is not equal to itself, but Python finds it when it is the same object, also inside of a tuple."

	(aKey isArray and: [ anotherKey isArray ]) ifFalse: [ ^ aKey == anotherKey or: [ aKey = anotherKey ] ].
	aKey size = anotherKey size ifFalse: [ ^ false ].
	aKey with: anotherKey do: [ :each :other | (self is: each sameAs: other) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'testing' }
JinjaDictEntry >> isFor: aKey [

	^ self is: lookupKey sameAs: aKey
]

{ #category : 'accessing' }
JinjaDictEntry >> lookupKey [

	^ lookupKey
]

{ #category : 'accessing' }
JinjaDictEntry >> lookupKey: anObject [

	lookupKey := anObject
]

{ #category : 'accessing' }
JinjaDictEntry >> next [

	^ next
]

{ #category : 'accessing' }
JinjaDictEntry >> next: anEntryOrNil [

	next := anEntryOrNil
]

{ #category : 'adding' }
JinjaDictEntry >> with: anEntry in: aTable [
	"Answer what holds the entry and all of mine. It is a table of its own when we are too many."

	(aTable isCrowdedBy: self) ifTrue: [ ^ JinjaCrowdedKeyTable withAll: (self chain copyWith: anEntry) ].
	anEntry next: self.
	^ anEntry
]

{ #category : 'removing' }
JinjaDictEntry >> without: anEntry [
	"Answer what is left of me and those that come after me without the entry, or nil."

	| each |
	anEntry == self ifTrue: [ ^ next ].
	each := self.
	[ each next == anEntry ] whileFalse: [ each := each next ].
	each next: anEntry next
]
