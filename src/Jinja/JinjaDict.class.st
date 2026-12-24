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
		'associations'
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

{ #category : 'accessing' }
JinjaDict >> associations [

	^ associations values asArray
]

{ #category : 'accessing' }
JinjaDict >> at: aKey [

	^ self at: aKey ifAbsent: [ KeyNotFound signalFor: aKey ]
]

{ #category : 'accessing' }
JinjaDict >> at: aKey ifAbsent: aBlock [

	^ (associations at: (self keyFor: aKey) ifAbsent: [ ^ aBlock value ]) value
]

{ #category : 'accessing' }
JinjaDict >> at: aKey put: aValue [
	"An equal key that is there already stays, as in Python."

	(associations at: (self keyFor: aKey) ifAbsentPut: [ aKey -> nil ]) value: aValue.
	^ aValue
]

{ #category : 'testing' }
JinjaDict >> includesKey: aKey [

	^ associations includesKey: (self keyFor: aKey)
]

{ #category : 'initialization' }
JinjaDict >> initialize [

	super initialize.
	associations := OrderedDictionary new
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

	associations valuesDo: [ :each | aBlock value: each key value: each value ]
]

{ #category : 'removing' }
JinjaDict >> removeAll [

	associations removeAll
]

{ #category : 'removing' }
JinjaDict >> removeKey: aKey ifAbsent: aBlock [
	"Answer the value that the key had."

	^ (associations removeKey: (self keyFor: aKey) ifAbsent: [ ^ aBlock value ]) value
]

{ #category : 'accessing' }
JinjaDict >> size [

	^ associations size
]

{ #category : 'accessing' }
JinjaDict >> values [

	^ self associations collect: [ :each | each value ]
]
