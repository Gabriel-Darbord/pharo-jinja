Class {
	#name : 'JinjaBuiltin',
	#superclass : 'JinjaObject',
	#instVars : [
		'name',
		'kind',
		'selector',
		'signature',
		'canFold'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JinjaBuiltin class >> allIn: aCallablesClass [
	"Answer a dictionary with the functions that the pragmas of the class declare, by name."

	| found |
	found := Dictionary new.
	aCallablesClass methods do: [ :method |
		method pragmas do: [ :pragma | (self from: pragma) ifNotNil: [ :builtin | found at: builtin name put: builtin ] ] ].
	^ found
]

{ #category : 'instance creation' }
JinjaBuiltin class >> from: aPragma [
	"Answer the function, or nil when the pragma is about something else."

	| kind |
	kind := self kinds at: aPragma selector ifAbsent: [ ^ nil ].
	^ self new
		  setName: aPragma arguments first
		  kind: kind
		  selector: aPragma methodSelector
		  signature: (JinjaSignature from: aPragma arguments second)
		  canFold: (aPragma method hasPragmaNamed: #jinjaChanges) not
]

{ #category : 'private' }
JinjaBuiltin class >> kinds [
	"Answer which message to a context gives the receiver, by pragma."

	^ Dictionary newFromPairs: #( #jinjaFilter:arguments: #filters #jinjaTest:arguments: #tests #jinjaGlobal:arguments:
	     #globals )
]

{ #category : 'calling' }
JinjaBuiltin >> bind: arguments keywords: keywords [

	^ signature bind: arguments keywords: keywords for: name
]

{ #category : 'calling' }
JinjaBuiltin >> call: arguments keywords: keywords in: aFrame [

	^ (aFrame context perform: kind) perform: selector withArguments: (self bind: arguments keywords: keywords)
]

{ #category : 'testing' }
JinjaBuiltin >> canFold [
	"Answer whether I give the same result each time."

	^ canFold
]

{ #category : 'testing' }
JinjaBuiltin >> isBuiltin [

	^ true
]

{ #category : 'testing' }
JinjaBuiltin >> isCallable [

	^ true
]

{ #category : 'testing' }
JinjaBuiltin >> isFixed [

	^ signature isFixed
]

{ #category : 'accessing' }
JinjaBuiltin >> name [

	^ name
]

{ #category : 'printing' }
JinjaBuiltin >> printTemplateOn: aStream in: aRun [

	aStream
		nextPutAll: '<function ';
		nextPutAll: name;
		nextPut: $>
]

{ #category : 'accessing' }
JinjaBuiltin >> pythonName [

	^ 'function'
]

{ #category : 'accessing' }
JinjaBuiltin >> selector [

	^ selector
]

{ #category : 'initialization' }
JinjaBuiltin >> setName: aString kind: aSymbol selector: aSelector signature: aSignature canFold: aBoolean [

	name := aString.
	kind := aSymbol.
	selector := aSelector.
	signature := aSignature.
	canFold := aBoolean
]

{ #category : 'accessing' }
JinjaBuiltin >> signature [

	^ signature
]
