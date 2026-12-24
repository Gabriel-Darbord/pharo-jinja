"
I know what Python does with the values of one of its types. Each Pharo object that a template sees answers one of my instances to `jinjaType`, and all operations of a template go through it: nothing else is ever sent to the object.

| Pharo | Python |
| --- | --- |
| `nil` | `None` |
| `true`, `false` | `True`, `False` |
| Integer | `int` |
| Float, Fraction, ScaledDecimal | `float` |
| String, Symbol, Character | `str` |
| Array, OrderedCollection, Interval, other collections | `list` |
| Dictionary, OrderedDictionary | `dict` |
| Set | `set` |
| JinjaTuple | `tuple` |
| any other object | an object with the attributes that the environment allows |

An operation that Python does not know for a type signals a `JinjaTypeError`. The operators answer `JinjaMissing` instead, so that the type of the other operand can be asked.

```smalltalk
| run |
run := JinjaRun new.
#(1 2) jinjaType name. ""'list'""
3 jinjaType textOf: 3 in: run ""'3'""
```
"
Class {
	#name : 'JinjaType',
	#superclass : 'Object',
	#classInstVars : [
		'instance',
		'members'
	],
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'class initialization' }
JinjaType class >> forgetMembers [

	members := nil
]

{ #category : 'accessing' }
JinjaType class >> instance [

	^ instance ifNil: [ instance := self new ]
]

{ #category : 'accessing' }
JinjaType class >> members [
	"Answer what a template can use of the values of this type, by name."

	^ members ifNil: [ members := JinjaMember allIn: self ]
]

{ #category : 'class initialization' }
JinjaType class >> resetMembers [
	"Look at the pragmas again, after a method with one has changed."

	self withAllSubclassesDo: [ :each | each forgetMembers ]
]

{ #category : 'operators' }
JinjaType >> add: aValue with: anotherValue in: aRun [

	^ JinjaMissing
]

{ #category : 'collections' }
JinjaType >> at: aKey of: aValue in: aRun [
	"Answer the element, or JinjaMissing when Python would signal an error that Jinja turns into an undefined value."

	^ JinjaMissing
]

{ #category : 'members' }
JinjaType >> attribute: aString of: aValue in: aRun [
	"Answer the attribute or method, or JinjaMissing when there is none."

	| member |
	member := self class members at: aString ifAbsent: [ ^ self hiddenAttribute: aString of: aValue in: aRun ].
	member isAttribute ifTrue: [ ^ self perform: member selector with: aValue ].
	(member isMutator and: [ (aRun canChange: aValue) not ]) ifTrue: [ ^ aRun unsafeAttribute: aString of: aValue ].
	^ JinjaBoundMethod of: member owner: self receiver: aValue
]

{ #category : 'printing' }
JinjaType >> brackets [
	"Answer the two characters around the elements, or nil."

	^ nil
]

{ #category : 'members' }
JinjaType >> call: aValue with: arguments keywords: keywords in: aFrame [

	self fail: '{1} object is not callable' with: (self nameOf: aValue)
]

{ #category : 'members' }
JinjaType >> callMethod: aString of: aValue with: arguments keywords: keywords in: aFrame [
	"Call the method in one step, or answer JinjaMissing when it has to be looked up as a value first."

	| member |
	member := self class members at: aString ifAbsent: [ ^ JinjaMissing ].
	member isAttribute ifTrue: [ ^ JinjaMissing ].
	(member isMutator and: [ (aFrame run canChange: aValue) not ]) ifTrue: [ ^ JinjaMissing ].
	^ self
		  perform: member
		  of: aValue
		  arguments: (member signature bind: arguments keywords: keywords for: aString)
		  in: aFrame
]

{ #category : 'testing' }
JinjaType >> canFold [
	"Answer whether a value of mine can be computed once for all renderings. It can not when a template could change it."

	^ false
]

{ #category : 'testing' }
JinjaType >> canFold: aValue in: aRun [
	"Answer whether the value never changes, so that all renderings can share it."

	^ self canFold
]

{ #category : 'testing' }
JinjaType >> canRepeat: aValue in: aRun [
	"Answer whether the value holds nothing but what is constant, so that it can be made again for each rendering."

	^ self canFold: aValue in: aRun
]

{ #category : 'printing' }
JinjaType >> closingFor: aValue [

	^ self brackets last asString
]

{ #category : 'accessing' }
JinjaType >> describe: aValue [
	"Answer how Jinja speaks of the value when something is undefined in it."

	^ (self nameOf: aValue) , ' object'
]

{ #category : 'operators' }
JinjaType >> divide: aValue with: anotherValue in: aRun [

	^ JinjaMissing
]

{ #category : 'collections' }
JinjaType >> does: aValue contain: anotherValue in: aRun [

	self fail: 'argument of type {1} is not iterable' with: (self nameOf: aValue)
]

{ #category : 'comparing' }
JinjaType >> does: aValue equal: anotherValue in: aRun [

	^ aValue == anotherValue
]

{ #category : 'values' }
JinjaType >> escapedTextOf: aValue in: aRun [
	"Answer the text to write into HTML."

	^ JinjaText escape: (self textOf: aValue in: aRun)
]

{ #category : 'errors' }
JinjaType >> fail: aString with: aName [

	JinjaTypeError signal: (aString format: { (JinjaText quote: aName) })
]

{ #category : 'values' }
JinjaType >> failUnhashable: aValue [

	self fail: 'unhashable type: {1}' with: (self nameOf: aValue)
]

{ #category : 'values' }
JinjaType >> floatFrom: aValue in: aRun [
	"Answer what `float` does."

	self fail: 'float() argument must be a string or a real number, not {1}' with: (self nameOf: aValue)
]

{ #category : 'operators' }
JinjaType >> floorDivide: aValue with: anotherValue in: aRun [

	^ JinjaMissing
]

{ #category : 'members' }
JinjaType >> hiddenAttribute: aString of: aValue in: aRun [
	"What starts with two underscores exists in Python, but no template may use it."

	^ (JinjaText isHidden: aString)
		  ifTrue: [ aRun unsafeAttribute: aString of: aValue ]
		  ifFalse: [ JinjaMissing ]
]

{ #category : 'values' }
JinjaType >> integerFrom: aValue in: aRun [
	"Answer what `int` does."

	self fail: 'int() argument must be a string, a bytes-like object or a real number, not {1}' with: (self nameOf: aValue)
]

{ #category : 'comparing' }
JinjaType >> is: aValue atMost: anotherValue in: aRun [
	"Answer JinjaMissing when Python can not compare the two."

	^ JinjaMissing
]

{ #category : 'comparing' }
JinjaType >> is: aValue lessThan: anotherValue in: aRun [
	"Answer JinjaMissing when Python can not compare the two."

	^ JinjaMissing
]

{ #category : 'testing' }
JinjaType >> isCallable: aValue [

	^ false
]

{ #category : 'testing' }
JinjaType >> isIndexed: aValue [
	"Answer whether `value[0]` makes sense."

	^ false
]

{ #category : 'testing' }
JinjaType >> isIntegral [
	"Answer whether Python takes my values as an index."

	^ false
]

{ #category : 'testing' }
JinjaType >> isIterable: aValue [

	^ false
]

{ #category : 'testing' }
JinjaType >> isJsonArray [
	"Answer whether my values are lists for JSON."

	^ false
]

{ #category : 'testing' }
JinjaType >> isMapping [

	^ false
]

{ #category : 'testing' }
JinjaType >> isMarkup [

	^ false
]

{ #category : 'testing' }
JinjaType >> isNumeric [

	^ false
]

{ #category : 'testing' }
JinjaType >> isSafe: aValue [
	"Answer whether the value goes into HTML without a change."

	^ self isMarkup
]

{ #category : 'testing' }
JinjaType >> isSized: aValue [

	^ false
]

{ #category : 'testing' }
JinjaType >> isText [
	"Answer whether my values are strings, safe ones included."

	^ false
]

{ #category : 'values' }
JinjaType >> isTrue: aValue in: aRun [

	^ true
]

{ #category : 'testing' }
JinjaType >> isTuple [
	"Answer whether my values are tuples, those of the filter `groupby` included."

	^ false
]

{ #category : 'testing' }
JinjaType >> isUndefined [

	^ false
]

{ #category : 'collections' }
JinjaType >> iteratorOf: aValue in: aRun [

	self fail: '{1} object is not iterable' with: (self nameOf: aValue)
]

{ #category : 'values' }
JinjaType >> keyOf: aValue [
	"Answer an object that is equal to the one of another value when both are the same key of a dictionary for Python."

	^ aValue
]

{ #category : 'operators' }
JinjaType >> modulo: aValue with: anotherValue in: aRun [

	^ JinjaMissing
]

{ #category : 'operators' }
JinjaType >> multiply: aValue with: anotherValue in: aRun [

	^ JinjaMissing
]

{ #category : 'accessing' }
JinjaType >> name [
	"Answer how Python calls the type."

	^ 'object'
]

{ #category : 'accessing' }
JinjaType >> nameOf: aValue [
	"Answer how Python calls the type of the value."

	^ self name
]

{ #category : 'operators' }
JinjaType >> negate: aValue in: aRun [

	self fail: 'bad operand type for unary -: {1}' with: (self nameOf: aValue)
]

{ #category : 'members' }
JinjaType >> perform: aMember of: aValue arguments: arguments in: aFrame [
	"Run one of my methods for a JinjaBoundMethod."

	aFrame run tick.
	^ self perform: aMember selector withArguments: { aValue } , arguments , { aFrame run }
]

{ #category : 'operators' }
JinjaType >> plus: aValue in: aRun [

	self fail: 'bad operand type for unary +: {1}' with: (self nameOf: aValue)
]

{ #category : 'operators' }
JinjaType >> power: aValue with: anotherValue in: aRun [

	^ JinjaMissing
]

{ #category : 'values' }
JinjaType >> print: aValue on: aStream in: aRun [
	"Write what `repr` answers."

	self subclassResponsibility
]

{ #category : 'printing' }
JinjaType >> printMethod: aMember of: aValue on: aStream in: aRun [

	aStream
		nextPutAll: '<built-in method ';
		nextPutAll: aMember name;
		nextPutAll: ' of ';
		nextPutAll: (self nameOf: aValue);
		nextPutAll: ' object>'
]

{ #category : 'printing' }
JinjaType >> printPythonMethod: aMember of: aValue on: aStream in: aRun [
	"The method is written in Python, and not in C."

	aStream
		nextPutAll: '<bound method ';
		nextPutAll: (self nameOf: aValue);
		nextPut: $.;
		nextPutAll: aMember name;
		nextPutAll: ' of '.
	self print: aValue on: aStream in: aRun.
	aStream nextPut: $>
]

{ #category : 'operators' }
JinjaType >> reflected: aValue with: anotherValue in: aRun [
	"Compute with a left operand whose type can not. Answer JinjaMissing when I can not either."

	^ JinjaMissing
]

{ #category : 'operators' }
JinjaType >> reflectedAdd: aValue with: anotherValue in: aRun [
	"Compute `anotherValue + aValue` when the type of the other value can not."

	^ self reflected: aValue with: anotherValue in: aRun
]

{ #category : 'operators' }
JinjaType >> reflectedMultiply: aValue with: anotherValue in: aRun [
	"Compute `anotherValue * aValue` when the type of the other value can not."

	^ self reflected: aValue with: anotherValue in: aRun
]

{ #category : 'errors' }
JinjaType >> refusalToAdd: aValue [
	"Answer what Python says in place of its usual message, or nil."

	^ nil
]

{ #category : 'errors' }
JinjaType >> refusalToMultiplyWith: aValue [
	"Answer what Python says in place of its usual message, or nil."

	^ nil
]

{ #category : 'accessing' }
JinjaType >> reverseIteratorNameOf: aValue [

	^ 'reversed'
]

{ #category : 'accessing' }
JinjaType >> reversedElementsOf: aValue in: aRun [
	"Answer an array, or JinjaMissing when Python can not go backwards over the value."

	^ JinjaMissing
]

{ #category : 'collections' }
JinjaType >> sizeOf: aValue in: aRun [

	self fail: 'object of type {1} has no len()' with: (self nameOf: aValue)
]

{ #category : 'collections' }
JinjaType >> slice: aValue from: start to: stop by: step in: aRun [

	self fail: '{1} object is not subscriptable' with: (self nameOf: aValue)
]

{ #category : 'operators' }
JinjaType >> subtract: aValue with: anotherValue in: aRun [

	^ JinjaMissing
]

{ #category : 'values' }
JinjaType >> textOf: aValue in: aRun [
	"Answer what `str` does."

	^ String streamContents: [ :stream | self print: aValue on: stream in: aRun ]
]
