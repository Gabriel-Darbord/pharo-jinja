"
I am a Pharo block that a template can call. A block that is not wrapped in one of my instances can not be called, so that no block gets into the hands of a template by accident.

```smalltalk
(JinjaTemplate fromString: '{{ add(1, 2) }}') render: { 'add' -> (JinjaFunction on: [ :a :b | a + b ]) } asDictionary
	""'3'""
```

- `on:` passes the arguments of the call.
- `withKeywords:` passes a dictionary of the named arguments after them.
- `withContext:` passes the `JinjaContext` before them.
"
Class {
	#name : 'JinjaFunction',
	#superclass : 'JinjaObject',
	#instVars : [
		'name',
		'block',
		'wantsContext',
		'wantsKeywords'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JinjaFunction class >> on: aBlock [

	^ self new block: aBlock
]

{ #category : 'instance creation' }
JinjaFunction class >> withContext: aBlock [
	"The first argument of the block is the JinjaContext of the call."

	^ (self on: aBlock) wantsContext: true
]

{ #category : 'instance creation' }
JinjaFunction class >> withKeywords: aBlock [
	"The last argument of the block is a dictionary with the named arguments of the call."

	^ (self on: aBlock) wantsKeywords: true
]

{ #category : 'accessing' }
JinjaFunction >> block: aBlock [

	block := aBlock
]

{ #category : 'template' }
JinjaFunction >> call: arguments keywords: keywords in: aFrame [

	| values expected |
	values := wantsContext
		          ifTrue: [ { aFrame callContext } , arguments ]
		          ifFalse: [ arguments ].
	wantsKeywords
		ifTrue: [ values := values copyWith: (JinjaDict withAll: keywords) ]
		ifFalse: [
				keywords ifNotEmpty: [
						JinjaTypeError signal: ('{1}() takes no keyword argument {2}' format: {
									 name.
									 (JinjaText quote: keywords first key) }) ] ].
	expected := block numArgs - (values size - arguments size).
	arguments size = expected ifFalse: [
			JinjaTypeError signal: ('{1}() takes {2} arguments but {3} were given' format: {
						 name.
						 expected.
						 arguments size }) ].
	^ (block valueWithArguments: values) asJinjaValue
]

{ #category : 'testing' }
JinjaFunction >> canFold [
	"A block of the program may answer something else each time."

	^ false
]

{ #category : 'initialization' }
JinjaFunction >> initialize [

	super initialize.
	name := 'function'.
	wantsContext := wantsKeywords := false
]

{ #category : 'testing' }
JinjaFunction >> isBuiltin [

	^ false
]

{ #category : 'testing' }
JinjaFunction >> isCallable [

	^ true
]

{ #category : 'accessing' }
JinjaFunction >> name [

	^ name
]

{ #category : 'accessing' }
JinjaFunction >> name: aString [
	"The name is for the errors."

	name := aString
]

{ #category : 'template' }
JinjaFunction >> printTemplateOn: aStream in: aRun [

	aStream
		nextPutAll: '<function ';
		nextPutAll: name;
		nextPut: $>
]

{ #category : 'accessing' }
JinjaFunction >> pythonName [

	^ 'function'
]

{ #category : 'accessing' }
JinjaFunction >> wantsContext [

	^ wantsContext
]

{ #category : 'accessing' }
JinjaFunction >> wantsContext: aBoolean [

	wantsContext := aBoolean
]

{ #category : 'accessing' }
JinjaFunction >> wantsKeywords: aBoolean [

	wantsKeywords := aBoolean
]
