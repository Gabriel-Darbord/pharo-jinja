"
I am what `keys()`, `values()` and `items()` of a dictionary answer. I follow the changes of the dictionary, and have no index. My subclasses say what I show of it.
"
Class {
	#name : 'JinjaDictView',
	#superclass : 'JinjaObject',
	#instVars : [
		'dictionary'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaDictView class >> on: aDictionary [

	^ self new setDictionary: aDictionary
]

{ #category : 'accessing' }
JinjaDictView >> dictionary [

	^ dictionary
]

{ #category : 'accessing' }
JinjaDictView >> elementFor: aKey [
	"Answer what I show for the key."

	self subclassResponsibility
]

{ #category : 'template' }
JinjaDictView >> equals: aValue in: aRun [

	self == aValue ifTrue: [ ^ true ].
	(self isSetLike and: [ (aValue isKindOf: JinjaDictView) and: [ aValue isSetLike ] ]) ifFalse: [ ^ false ].
	dictionary size = aValue dictionary size ifFalse: [ ^ false ].
	(aValue iteratorIn: aRun) do: [ :each | (self includes: each in: aRun) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'template' }
JinjaDictView >> is: anObject disjointIn: aRun [
	"Answer whether no element is in both."

	^ (aRun nextOf: (aRun iteratorOf: anObject) that: [ :each | self includes: each in: aRun ]) == JinjaMissing
]

{ #category : 'testing' }
JinjaDictView >> isIterable [

	^ true
]

{ #category : 'testing' }
JinjaDictView >> isSetLike [
	"Answer whether Python compares me with other views as a set."

	^ true
]

{ #category : 'testing' }
JinjaDictView >> isSized [

	^ true
]

{ #category : 'template' }
JinjaDictView >> iteratorIn: aRun [

	| keys |
	keys := dictionary jinjaType iteratorOf: dictionary in: aRun.
	^ JinjaGenerator on: [
			  | key |
			  key := keys next.
			  key == JinjaMissing
				  ifTrue: [ key ]
				  ifFalse: [ self elementFor: key ] ]
]

{ #category : 'template' }
JinjaDictView >> perform: aMember of: aReceiver arguments: arguments in: aFrame [
	"My method goes over a value of the template, so it needs the rendering too."

	^ self perform: aMember selector withArguments: (arguments copyWith: aFrame run)
]

{ #category : 'template' }
JinjaDictView >> printTemplateOn: aStream in: aRun [

	aStream
		nextPutAll: self pythonName;
		nextPut: $(.
	aRun print: (JinjaList withAll: (self iteratorIn: aRun) toArray) on: aStream.
	aStream nextPut: $)
]

{ #category : 'template values' }
JinjaDictView >> reversedElementsIn: aRun [

	^ (self iteratorIn: aRun) toArray reversed
]

{ #category : 'initialization' }
JinjaDictView >> setDictionary: aDictionary [

	dictionary := aDictionary
]

{ #category : 'template' }
JinjaDictView >> sizeIn: aRun [

	^ dictionary size
]
