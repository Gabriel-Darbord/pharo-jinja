"
I find the entry of a key in a `JinjaDict`, and stay fast when somebody has chosen the keys to make me slow.

The hash of Pharo is the same in every image, so a template can hold many keys that all fall into the same place of a hash table. Each key is then compared with all others. Two things prevent this:

- I change the hash with two random numbers that no template can know.
- Keys that have the same hash in Pharo go into a `JinjaCrowdedKeyTable` when there are more than a few.

```smalltalk
| table |
table := JinjaKeyTable new.
table add: (JinjaDictEntry key: 'a' value: 1 lookupKey: 'a').
(table entryFor: 'a') value ""1""
```
"
Class {
	#name : 'JinjaKeyTable',
	#superclass : 'Object',
	#instVars : [
		'buckets'
	],
	#classVars : [
		'Base',
		'Factor',
		'Offset'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'class initialization' }
JinjaKeyTable class >> drawNumbers [
	"Draw new random numbers. What was made with the old ones finds its keys no more, so I do this once in an image."

	| random |
	random := Random new.
	Factor := random nextInteger: self prime - 1.
	Offset := random nextInteger: self prime - 1.
	Base := random nextInteger: self prime - 1
]

{ #category : 'computing' }
JinjaKeyTable class >> hashOfName: aString [
	"Answer a hash that depends on a random number. It takes longer than the one of Pharo, and names are short."

	| prime total |
	prime := self prime.
	total := aString size.
	aString do: [ :each | total := total * Factor + each asInteger \\ prime ].
	^ total
]

{ #category : 'class initialization' }
JinjaKeyTable class >> initialize [
	"Keep the numbers when a new version of the library is loaded, for the dictionaries that exist already."

	Factor ifNil: [ self drawNumbers ]
]

{ #category : 'accessing' }
JinjaKeyTable class >> prime [
	"Answer the largest prime number below 2 ** 28. Products of two smaller numbers are still a SmallInteger."

	^ 268435399
]

{ #category : 'adding' }
JinjaKeyTable >> add: anEntry [
	"The key of the entry is not in me yet."

	| hash |
	hash := self hashOf: anEntry lookupKey.
	buckets
		at: hash
		put: ((buckets at: hash ifAbsent: [ nil ]) ifNil: [ anEntry ] ifNotNil: [ :bucket | bucket with: anEntry in: self ])
]

{ #category : 'accessing' }
JinjaKeyTable >> entryFor: aKey [
	"Answer the entry of the key, or nil."

	^ (buckets at: (self hashOf: aKey) ifAbsent: [ ^ nil ]) entryFor: aKey
]

{ #category : 'private' }
JinjaKeyTable >> hashOf: aKey [

	^ (aKey hash bitAnd: 16rFFFFFFF) * Factor + Offset \\ self class prime
]

{ #category : 'initialization' }
JinjaKeyTable >> initialize [

	super initialize.
	buckets := Dictionary new
]

{ #category : 'testing' }
JinjaKeyTable >> isCrowdedBy: anEntry [
	"Answer whether too many entries have the same hash as this one."

	^ anEntry chain size >= 8
]

{ #category : 'removing' }
JinjaKeyTable >> remove: anEntry [

	| hash |
	hash := self hashOf: anEntry lookupKey.
	((buckets at: hash) without: anEntry) ifNil: [ buckets removeKey: hash ] ifNotNil: [ :bucket | buckets at: hash put: bucket ].
	anEntry next: nil
]

{ #category : 'adding' }
JinjaKeyTable >> with: anEntry in: aTable [
	"I am in the place of the entries that another table can not tell apart."

	self add: anEntry
]

{ #category : 'removing' }
JinjaKeyTable >> without: anEntry [

	self remove: anEntry.
	buckets ifEmpty: [ ^ nil ]
]
