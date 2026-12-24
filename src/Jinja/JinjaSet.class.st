"
I am a set that a method of a set has made in a template. Nothing changes me. I keep the order in which the elements came, and know that `1`, `1.0` and `True` are the same element for Python.

```smalltalk
| expression |
expression := JinjaEnvironment new expressionFromString: 'letters.union([""b""])'.
(expression valueWith: { 'letters' -> (Set with: 'a') } asDictionary) asArray ""#('a' 'b')""
```
"
Class {
	#name : 'JinjaSet',
	#superclass : 'Collection',
	#instVars : [
		'elements'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaSet class >> keysOf: aDict [
	"The dictionary must not change any more."

	^ self new setElements: aDict
]

{ #category : 'comparing' }
JinjaSet >> = anObject [
	"A Set with the same elements is equal to me. It only compares itself with sets of its own kind, so that `aSet = aJinjaSet` is false."

	^ self == anObject or: [ self species = anObject species and: [ self size = anObject size and: [ self asSet = anObject asSet ] ] ]
]

{ #category : 'adding' }
JinjaSet >> add: anObject [

	self shouldNotImplement
]

{ #category : 'accessing' }
JinjaSet >> asJinjaValue [

	^ self
]

{ #category : 'copying' }
JinjaSet >> copy [
	"A copy is made to be changed, which I can not be."

	^ self asSet
]

{ #category : 'enumerating' }
JinjaSet >> do: aBlock [

	elements keysAndValuesDo: [ :key :value | aBlock value: key ]
]

{ #category : 'comparing' }
JinjaSet >> hash [

	^ self asSet hash
]

{ #category : 'testing' }
JinjaSet >> includes: anObject [

	^ elements includesKey: anObject asJinjaValue
]

{ #category : 'accessing' }
JinjaSet >> jinjaType [

	^ JinjaSetType instance
]

{ #category : 'removing' }
JinjaSet >> remove: anObject ifAbsent: aBlock [

	self shouldNotImplement
]

{ #category : 'initialization' }
JinjaSet >> setElements: aDict [

	elements := aDict
]

{ #category : 'accessing' }
JinjaSet >> size [

	^ elements size
]

{ #category : 'private' }
JinjaSet >> species [

	^ Set
]
