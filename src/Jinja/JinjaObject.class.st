"
I am a value that Jinja itself gives to a template: a macro, the variable `loop`, a namespace, a function.

My subclasses say what a template can do with them. A method with the pragma `<jinjaMethod: 'cycle' arguments: #('*args')>` can be called under that name, and one with `<jinjaAttribute: 'index'>` can be read. Nothing else can be reached.
"
Class {
	#name : 'JinjaObject',
	#superclass : 'Object',
	#classInstVars : [
		'members'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'class initialization' }
JinjaObject class >> forgetMembers [

	members := nil
]

{ #category : 'accessing' }
JinjaObject class >> members [
	"Answer what a template can use of my instances, by name."

	^ members ifNil: [ members := JinjaMember allIn: self ]
]

{ #category : 'class initialization' }
JinjaObject class >> resetMembers [
	"Look at the pragmas again, after a method with one has changed."

	self withAllSubclassesDo: [ :each | each forgetMembers ]
]

{ #category : 'template' }
JinjaObject >> attribute: aString in: aRun [
	"Answer the attribute or method, or JinjaMissing."

	| member |
	member := self class members at: aString ifAbsent: [ ^ JinjaMissing ].
	^ member isAttribute
		  ifTrue: [ self perform: member selector ]
		  ifFalse: [ JinjaBoundMethod of: member owner: self receiver: self ]
]

{ #category : 'template' }
JinjaObject >> call: arguments keywords: keywords in: aFrame [

	JinjaTypeError signal: ('{1} object is not callable' format: { (JinjaText quote: self pythonName) })
]

{ #category : 'template' }
JinjaObject >> equals: aValue in: aRun [

	^ self == aValue
]

{ #category : 'template' }
JinjaObject >> escapedTextIn: aRun [

	^ JinjaText escape: (self textIn: aRun)
]

{ #category : 'template' }
JinjaObject >> includes: aValue in: aRun [

	(self iteratorIn: aRun) do: [ :each | (aRun does: each equal: aValue) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
JinjaObject >> isCallable [

	^ false
]

{ #category : 'testing' }
JinjaObject >> isIndexed [

	^ false
]

{ #category : 'testing' }
JinjaObject >> isIterable [

	^ false
]

{ #category : 'testing' }
JinjaObject >> isSafe [
	"Answer whether I go into HTML without a change."

	^ false
]

{ #category : 'testing' }
JinjaObject >> isSized [

	^ false
]

{ #category : 'template' }
JinjaObject >> isTrueIn: aRun [

	^ self isSized not or: [ (self sizeIn: aRun) > 0 ]
]

{ #category : 'template' }
JinjaObject >> itemAt: aValue in: aRun [

	^ JinjaMissing
]

{ #category : 'template' }
JinjaObject >> iteratorIn: aRun [

	JinjaTypeError signal: ('{1} object is not iterable' format: { (JinjaText quote: self pythonName) })
]

{ #category : 'accessing' }
JinjaObject >> jinjaType [

	^ JinjaInternalType instance
]

{ #category : 'template' }
JinjaObject >> perform: aMember of: aReceiver arguments: arguments in: aFrame [
	"Run one of my methods for a JinjaBoundMethod."

	^ self perform: aMember selector withArguments: arguments
]

{ #category : 'template' }
JinjaObject >> printTemplateOn: aStream in: aRun [
	"Write what `repr` answers in Python."

	aStream
		nextPut: $<;
		nextPutAll: self pythonName;
		nextPut: $>
]

{ #category : 'accessing' }
JinjaObject >> pythonModule [
	"Answer the module of my class in Python with a dot, or an empty text when I am built into Python."

	^ ''
]

{ #category : 'accessing' }
JinjaObject >> pythonName [
	"Answer how Python calls a value like me."

	^ self class name allButFirst: 5
]

{ #category : 'accessing' }
JinjaObject >> reverseIteratorName [

	^ 'reversed'
]

{ #category : 'template values' }
JinjaObject >> reversedElementsIn: aRun [
	"Answer an array, or JinjaMissing when Python can not go backwards over me."

	^ JinjaMissing
]

{ #category : 'template' }
JinjaObject >> sizeIn: aRun [

	JinjaTypeError signal: ('object of type {1} has no len()' format: { (JinjaText quote: self pythonName) })
]

{ #category : 'template' }
JinjaObject >> textIn: aRun [

	^ String streamContents: [ :stream | self printTemplateOn: stream in: aRun ]
]
