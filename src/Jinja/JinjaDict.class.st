"
I am a dictionary that a template has made. I keep the order of the keys, and know that `1`, `1.0` and `True` are the same key for Python, which also accepts `None`.

```smalltalk
| dictionary |
dictionary := JinjaDict new.
dictionary at: 1 put: 'one'.
dictionary at: true ifAbsent: [ 'nothing' ] ""'one'""
```
"
Class {
	#name : 'JinjaDict',
	#superclass : 'Object',
	#instVars : [
		'table',
		'entries',
		'size'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaDict class >> withAll: associations [

	| new |
	new := self new.
	associations do: [ :each | new at: each key put: each value ].
	^ new
]

{ #category : 'private' }
JinjaDict >> addEntry: anEntry [

	table add: anEntry.
	entries addLast: anEntry.
	anEntry index: entries size.
	size := size + 1
]

{ #category : 'converting' }
JinjaDict >> asDictionary [

	^ self associations asDictionary
]

{ #category : 'converting' }
JinjaDict >> asOrderedDictionary [

	^ self associations asOrderedDictionary
]

{ #category : 'accessing' }
JinjaDict >> associations [

	^ (entries select: [ :each | each isNotNil ]) asArray
]

{ #category : 'accessing' }
JinjaDict >> at: aKey [

	^ self at: aKey ifAbsent: [ KeyNotFound signalFor: aKey ]
]

{ #category : 'accessing' }
JinjaDict >> at: aKey ifAbsent: aBlock [

	^ (table entryFor: (self keyFor: aKey)) ifNil: [ aBlock value ] ifNotNil: [ :entry | entry value ]
]

{ #category : 'accessing' }
JinjaDict >> at: aKey put: aValue [
	"An equal key that is there already stays, as in Python."

	| key |
	key := self keyFor: aKey.
	(table entryFor: key)
		ifNil: [ self addEntry: (JinjaDictEntry key: aKey value: aValue lookupKey: key) ]
		ifNotNil: [ :entry | entry value: aValue ].
	^ aValue
]

{ #category : 'testing' }
JinjaDict >> includesKey: aKey [

	^ (table entryFor: (self keyFor: aKey)) isNotNil
]

{ #category : 'initialization' }
JinjaDict >> initialize [

	super initialize.
	self removeAll
]

{ #category : 'testing' }
JinjaDict >> isEmpty [

	^ self size = 0
]

{ #category : 'testing' }
JinjaDict >> isNotEmpty [

	^ self isEmpty not
]

{ #category : 'accessing' }
JinjaDict >> jinjaType [

	^ JinjaDictType instance
]

{ #category : 'private' }
JinjaDict >> keyFor: aValue [

	^ aValue jinjaType keyOf: aValue
]

{ #category : 'accessing' }
JinjaDict >> keys [

	^ self associations collect: [ :each | each key ]
]

{ #category : 'enumerating' }
JinjaDict >> keysAndValuesDo: aBlock [

	entries do: [ :each | each ifNotNil: [ aBlock value: each key value: each value ] ]
]

{ #category : 'enumerating' }
JinjaDict >> keysDo: aBlock [

	self keysAndValuesDo: [ :key :value | aBlock value: key ]
]

{ #category : 'removing' }
JinjaDict >> removeAll [

	table := JinjaKeyTable new.
	entries := OrderedCollection new.
	size := 0
]

{ #category : 'private' }
JinjaDict >> removeEmptyPlaces [

	entries := entries select: [ :each | each isNotNil ].
	entries withIndexDo: [ :each :index | each index: index ]
]

{ #category : 'private' }
JinjaDict >> removeEntry: anEntry [
	"The places in the middle stay empty for a while, so that many keys can be removed one after the other."

	table remove: anEntry.
	entries at: anEntry index put: nil.
	size := size - 1.
	[ entries isNotEmpty and: [ entries last isNil ] ] whileTrue: [ entries removeLast ].
	entries size > (size * 2 + 8) ifTrue: [ self removeEmptyPlaces ]
]

{ #category : 'removing' }
JinjaDict >> removeKey: aKey ifAbsent: aBlock [
	"Answer the value that the key had."

	^ (table entryFor: (self keyFor: aKey)) ifNil: [ aBlock value ] ifNotNil: [ :entry |
			  self removeEntry: entry.
			  entry value ]
]

{ #category : 'removing' }
JinjaDict >> removeLast [
	"Remove the key that came last, and answer it with its value."

	| last |
	last := entries last.
	self removeEntry: last.
	^ last
]

{ #category : 'accessing' }
JinjaDict >> size [

	^ size
]

{ #category : 'accessing' }
JinjaDict >> values [

	^ self associations collect: [ :each | each value ]
]

{ #category : 'enumerating' }
JinjaDict >> valuesDo: aBlock [

	self keysAndValuesDo: [ :key :value | aBlock value: value ]
]
