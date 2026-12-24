"
I load templates from the files of one or more directories, which are tried in their order. The name of a template is the path of its file with `/`. It can never lead out of the directory.

```smalltalk
| directory environment |
directory := FileSystem memory root.
directory / 'hello.txt' writeStreamDo: [ :stream | stream nextPutAll: 'Hello {{ name }}' ].
environment := JinjaEnvironment new loader: (JinjaFileLoader on: directory).
(environment templateNamed: 'hello.txt') render: { 'name' -> 'Ada' } asDictionary
	""'Hello Ada'""
```
"
Class {
	#name : 'JinjaFileLoader',
	#superclass : 'JinjaLoader',
	#instVars : [
		'directories'
	],
	#category : 'Jinja-Loading',
	#package : 'Jinja',
	#tag : 'Loading'
}

{ #category : 'instance creation' }
JinjaFileLoader class >> on: aFileReference [

	^ self onAll: { aFileReference }
]

{ #category : 'instance creation' }
JinjaFileLoader class >> onAll: fileReferences [

	^ self new setDirectories: (fileReferences collect: [ :each | each asFileReference ])
]

{ #category : 'testing' }
JinjaFileLoader >> isUnsafe: aSegment [
	"A colon names a drive or a stream on Windows."

	^ aSegment = '..' or: [ aSegment anySatisfy: [ :each | each = $\ or: [ each = $: or: [ each asInteger = 0 ] ] ] ]
]

{ #category : 'private' }
JinjaFileLoader >> segmentsOf: aString [
	"Refuse what could lead out of the directory."

	| segments |
	segments := ($/ split: aString) reject: [ :each | each isEmpty or: [ each = '.' ] ].
	(segments isEmpty or: [ segments anySatisfy: [ :each | self isUnsafe: each ] ]) ifTrue: [ self failToFind: aString ].
	^ segments
]

{ #category : 'initialization' }
JinjaFileLoader >> setDirectories: fileReferences [

	directories := fileReferences
]

{ #category : 'private' }
JinjaFileLoader >> sourceFrom: aFileReference [

	| time size |
	time := aFileReference modificationTime.
	size := aFileReference size.
	^ JinjaSource
		  text: (aFileReference readStreamDo: [ :stream | stream upToEnd ])
		  path: aFileReference
		  isCurrent: [ aFileReference exists and: [ aFileReference modificationTime = time and: [ aFileReference size = size ] ] ]
]

{ #category : 'accessing' }
JinjaFileLoader >> sourceNamed: aString [

	| segments |
	segments := self segmentsOf: aString.
	directories do: [ :each |
			| file |
			file := segments inject: each into: [ :directory :segment | directory / segment ].
			file isFile ifTrue: [ ^ self sourceFrom: file ] ].
	^ self failToFind: aString
]

{ #category : 'accessing' }
JinjaFileLoader >> templateNames [

	| names |
	names := Set new.
	directories do: [ :directory | directory allFiles do: [ :each | names add: ('/' join: (each relativeTo: directory) segments) ] ].
	^ names asArray sort
]
