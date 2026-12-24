"
I am one rendering of a template. I receive its text, know the line that is being rendered, and stop it when it takes too long, writes too much or goes too deep. `limits` says how much that is.

What a template computes asks me before it makes something big, so that `'x' * 10000000000` fails before it fills the memory.
"
Class {
	#name : 'JinjaRun',
	#superclass : 'Object',
	#instVars : [
		'environment',
		'limits',
		'output',
		'template',
		'lineNumber',
		'deadline',
		'depth',
		'printed',
		'modules',
		'context',
		'maximumMemory',
		'outermost',
		'marks',
		'operator'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JinjaRun class >> in: anEnvironment [

	^ self in: anEnvironment limits: anEnvironment limits
]

{ #category : 'instance creation' }
JinjaRun class >> in: anEnvironment limits: aLimits [

	^ self new setEnvironment: anEnvironment limits: aLimits
]

{ #category : 'collections' }
JinjaRun >> addTo: aDictionary from: aValue [
	"Add the pairs of a dictionary, or of a list of pairs. Python first asks an undefined value for its keys, and that fails."

	aValue jinjaType isUndefined ifTrue: [ ^ aValue failIn: self ].
	aValue jinjaType isMapping ifTrue: [
			^ aValue keysAndValuesDo: [ :key :value |
					  self tick.
					  aDictionary at: key asJinjaValue put: value asJinjaValue ] ].
	(self arrayFrom: aValue) withIndexDo: [ :each :index |
			| pair |
			self tick.
			pair := self pairFrom: each at: index - 1.
			aDictionary at: pair first asJinjaValue put: pair second asJinjaValue ]
]

{ #category : 'values' }
JinjaRun >> arrayFrom: aValue [
	"Answer all elements of something that a loop could go over."

	| elements iterator each |
	iterator := self iteratorOf: aValue.
	elements := OrderedCollection new.
	[ (each := iterator next) == JinjaMissing ] whileFalse: [
			self tick.
			elements addLast: each ].
	self checkSize: elements size.
	^ elements asArray
]

{ #category : 'elements' }
JinjaRun >> attribute: aString of: aValue [
	"Answer what `value.name` does: the attribute, else the element, else an undefined value."

	| type found |
	type := aValue jinjaType.
	found := type attribute: aString of: aValue in: self.
	found == JinjaMissing ifFalse: [ ^ found ].
	found := type at: aString of: aValue in: self.
	found == JinjaMissing ifFalse: [ ^ found ].
	^ environment undefinedClass hint: nil object: aValue name: aString
]

{ #category : 'running' }
JinjaRun >> call: aFunction with: arguments [
	"Call a function for a filter or a method that got it as an argument."

	^ aFunction jinjaType
		  call: aFunction
		  with: arguments
		  keywords: #(  )
		  in: self frame
]

{ #category : 'elements' }
JinjaRun >> canChange: aValue [
	"Answer whether a template may change the collection. It never can when the program made it."

	^ environment isImmutable not and: [ aValue class == JinjaList or: [ aValue class == JinjaDict ] ]
]

{ #category : 'writing' }
JinjaRun >> capture: aBlock [
	"Answer what is written while the block runs."

	| outer text |
	outer := output.
	output := JinjaOutput limit: limits maximumSize.
	outermost ifNil: [ outermost := output ].
	aBlock value.
	text := output contents.
	output := outer.
	self checkSize: text size.
	^ text
]

{ #category : 'limits' }
JinjaRun >> checkBits: anInteger [
	"An integer with so many binary digits is about to be made."

	anInteger * 3 // 10 > limits maximumDigits ifTrue: [
		JinjaLimitError signal: ('an integer has more than {1} digits' format: { limits maximumDigits }) ].
	self tick
]

{ #category : 'limits' }
JinjaRun >> checkInteger: anInteger [

	anInteger class == SmallInteger ifFalse: [ self checkBits: anInteger highBitOfMagnitude ].
	^ anInteger
]

{ #category : 'limits' }
JinjaRun >> checkMemory [
	"The memory may be full of objects that nobody needs any more."

	Smalltalk garbageCollect.
	self usedMemory > maximumMemory ifTrue: [
		JinjaLimitError signal: ('the rendering takes more than {1} bytes of memory' format: { limits maximumMemory }) ]
]

{ #category : 'limits' }
JinjaRun >> checkPositionOf: aStream [
	"A text grows on the stream."

	aStream position > limits maximumSize ifTrue: [ self checkSize: aStream position ]
]

{ #category : 'limits' }
JinjaRun >> checkSize: anInteger [
	"Something with so many characters or elements is about to be made."

	anInteger > limits maximumSize ifTrue: [
		JinjaLimitError signal: ('a value or the output has more than {1} characters or elements' format: { limits maximumSize }) ].
	self tick
]

{ #category : 'values' }
JinjaRun >> compare: aValue with: anotherValue symbol: aSymbol [
	"The symbol is the operator in the template: `<`, `<=`, `>` or `>=`. The types only know the first two, so the values change places for the others."

	| type anotherType result |
	self tick.
	operator := aSymbol.
	type := aValue jinjaType.
	anotherType := anotherValue jinjaType.
	type isUndefined ifTrue: [ aValue failIn: self ].
	anotherType isUndefined ifTrue: [ anotherValue failIn: self ].
	result := aSymbol == #<
		          ifTrue: [ type is: aValue lessThan: anotherValue in: self ]
		          ifFalse: [
				          aSymbol == #'<='
					          ifTrue: [ type is: aValue atMost: anotherValue in: self ]
					          ifFalse: [
							          aSymbol == #>
								          ifTrue: [ anotherType is: anotherValue lessThan: aValue in: self ]
								          ifFalse: [ anotherType is: anotherValue atMost: aValue in: self ] ] ].
	result == JinjaMissing ifFalse: [ ^ result ].
	JinjaTypeError signal: ('{1} not supported between instances of {2} and {3}' format: {
				 (JinjaText quote: aSymbol).
				 (JinjaText quote: (type nameOf: aValue)).
				 (JinjaText quote: (anotherType nameOf: anotherValue)) })
]

{ #category : 'computing' }
JinjaRun >> compute: aSymbol of: aValue with: anotherValue [
	"Answer what the operator does."

	self tick.
	^ (JinjaOperator for: aSymbol) apply: aValue with: anotherValue in: self
]

{ #category : 'elements' }
JinjaRun >> constantSlice: aValue from: start to: stop by: step [
	"Answer the slice of a constant, undefined when the value has none."

	^ [
		  aValue jinjaType
			  slice: aValue
			  from: start
			  to: stop
			  by: step
			  in: self ]
		  on: JinjaTypeError , JinjaKeyError , JinjaIndexError , JinjaAttributeError
		  do: [ environment undefinedClass hint: nil object: aValue name: (JinjaSlice from: start to: stop by: step) ]
]

{ #category : 'accessing' }
JinjaRun >> context [

	^ context
]

{ #category : 'accessing' }
JinjaRun >> context: aContext [

	context := aContext
]

{ #category : 'comparing' }
JinjaRun >> does: aValue contain: anotherValue [

	^ aValue jinjaType does: aValue contain: anotherValue in: self
]

{ #category : 'comparing' }
JinjaRun >> does: aValue equal: anotherValue [

	| type |
	type := anotherValue jinjaType.
	^ type isUndefined
		  ifTrue: [ type does: anotherValue equal: aValue in: self ]
		  ifFalse: [ aValue jinjaType does: aValue equal: anotherValue in: self ]
]

{ #category : 'running' }
JinjaRun >> enter: aRoutine do: aBlock [
	"Run a part that may be in another template. After an error, I still know where it happened."

	| outerTemplate outerLine value |
	outerTemplate := template.
	outerLine := lineNumber.
	template := aRoutine template.
	self tick.
	value := self nest: aBlock.
	template := outerTemplate.
	lineNumber := outerLine.
	^ value
]

{ #category : 'accessing' }
JinjaRun >> environment [

	^ environment
]

{ #category : 'values' }
JinjaRun >> escape: aValue [
	"Answer a safe string."

	^ aValue jinjaType isMarkup
		  ifTrue: [ aValue ]
		  ifFalse: [ JinjaMarkup on: (self escapedTextOf: aValue) ]
]

{ #category : 'values' }
JinjaRun >> escapedTextOf: aValue [

	self tick.
	^ aValue jinjaType escapedTextOf: aValue in: self
]

{ #category : 'templates' }
JinjaRun >> firstTemplateFor: aValue [
	"Answer the template, or the first one that exists when there are several names."

	| type names |
	type := aValue jinjaType.
	(type isText or: [ type isUndefined or: [ aValue isJinjaTemplate ] ]) ifTrue: [ ^ self templateFor: aValue ].
	(self isTrue: aValue) ifFalse: [
			JinjaTemplatesNotFound new
				names: #(  );
				signal: 'Tried to select from an empty list of templates.' ].
	names := self arrayFrom: aValue.
	names do: [ :each |
			[ ^ self templateFor: each ]
				on: JinjaTemplateNotFound , JinjaUndefinedError
				do: [ :error | error return ] ].
	^ JinjaTemplatesNotFound new
		  names: names;
		  signal:
			  ('none of the templates given were found: {1}' format: { (', ' join: (names collect: [ :each | self textOf: each ])) })
]

{ #category : 'accessing' }
JinjaRun >> frame [
	"Answer a frame without variables, for a call that comes from no place of the template."

	^ (JinjaFrame new: 0)
		  run: self;
		  context: context;
		  yourself
]

{ #category : 'values' }
JinjaRun >> integer: aValue [
	"Answer the number for something that Python only does with an integer."

	| type |
	type := aValue jinjaType.
	type isIntegral ifFalse: [
		JinjaTypeError signal: ('{1} object cannot be interpreted as an integer' format: { (JinjaText quote: (type nameOf: aValue)) }) ].
	^ type numberFrom: aValue
]

{ #category : 'comparing' }
JinjaRun >> is: aValue lessThan: anotherValue [

	^ self compare: aValue with: anotherValue symbol: #<
]

{ #category : 'comparing' }
JinjaRun >> is: aValue related: aSymbol to: anotherValue [

	aSymbol == #'==' ifTrue: [ ^ self does: aValue equal: anotherValue ].
	aSymbol == #'!=' ifTrue: [ ^ (self does: aValue equal: anotherValue) not ].
	aSymbol == #in ifTrue: [ ^ self does: anotherValue contain: aValue ].
	aSymbol == #notIn ifTrue: [ ^ (self does: anotherValue contain: aValue) not ].
	^ self compare: aValue with: anotherValue symbol: aSymbol
]

{ #category : 'comparing' }
JinjaRun >> is: aValue sameAs: anotherValue [
	"Compare two elements. Python takes an object for equal to itself without a look at it."

	aValue == anotherValue ifTrue: [ ^ true ].
	self tick.
	^ self does: aValue asJinjaValue equal: anotherValue asJinjaValue
]

{ #category : 'values' }
JinjaRun >> isElement: aValue before: anotherValue [
	"Compare the first elements that differ of two sequences, with the operator that compares the sequences. An error names the elements in the order of the template."

	^ (operator == #> or: [ operator == #'>=' ])
		  ifTrue: [ self compare: anotherValue with: aValue symbol: operator ]
		  ifFalse: [ self compare: aValue with: anotherValue symbol: operator ]
]

{ #category : 'testing' }
JinjaRun >> isSafe: aValue [

	^ aValue jinjaType isSafe: aValue
]

{ #category : 'values' }
JinjaRun >> isTrue: aValue [

	aValue == true ifTrue: [ ^ true ].
	aValue == false ifTrue: [ ^ false ].
	^ aValue jinjaType isTrue: aValue in: self
]

{ #category : 'elements' }
JinjaRun >> itemOf: aValue at: aKey [
	"Answer what `value[key]` does: the element, else the attribute, else an undefined value."

	| type found |
	type := aValue jinjaType.
	found := type at: aKey of: aValue in: self.
	found == JinjaMissing ifFalse: [ ^ found ].
	aKey jinjaType isText ifTrue: [
			found := type attribute: (self textOf: aKey) of: aValue in: self.
			found == JinjaMissing ifFalse: [ ^ found ] ].
	^ environment undefinedClass hint: nil object: aValue name: aKey
]

{ #category : 'values' }
JinjaRun >> iteratorOf: aValue [

	^ aValue jinjaType iteratorOf: aValue in: self
]

{ #category : 'values' }
JinjaRun >> join: strings [

	| size |
	size := strings inject: 0 into: [ :sum :each | sum + each size ].
	self checkSize: size.
	^ String new: size streamContents: [ :stream | strings do: [ :each | stream nextPutAll: each ] ]
]

{ #category : 'values' }
JinjaRun >> joinMarkup: values [
	"Answer a safe string when one of the values is one, and the plain text otherwise."

	^ (values anySatisfy: [ :each | each jinjaType isMarkup ])
		  ifTrue: [ JinjaMarkup on: (self join: (values collect: [ :each | self escapedTextOf: each ])) ]
		  ifFalse: [ self join: (values collect: [ :each | self textOf: each ]) ]
]

{ #category : 'accessing' }
JinjaRun >> limits [

	^ limits
]

{ #category : 'accessing' }
JinjaRun >> lineNumber [

	^ lineNumber
]

{ #category : 'accessing' }
JinjaRun >> lineNumber: anObject [

	lineNumber := anObject
]

{ #category : 'running' }
JinjaRun >> locateErrorsIn: aBlock [
	"Give each error that has no place yet the line that is rendered."

	^ aBlock
		  on: JinjaError
		  do: [ :error |
				  error hasPosition ifFalse: [
						  error
							  lineNumber: lineNumber;
							  templateName: template name;
							  templateSource: template source ].
				  error pass ]
]

{ #category : 'writing' }
JinjaRun >> mark: aString as: aSymbol [
	"Remember where a text that comes next in the whole output will be. A tag of an extension can use it."

	marks add: aSymbol -> (outermost size + 1 to: outermost size + aString size)
]

{ #category : 'accessing' }
JinjaRun >> marks [
	"Answer associations between a name and an interval of my whole text, in the order in which the parts ended."

	^ marks
]

{ #category : 'values' }
JinjaRun >> markupOf: aValue [
	"Answer the text as a safe string, without a change."

	^ aValue jinjaType isMarkup
		  ifTrue: [ aValue ]
		  ifFalse: [ JinjaMarkup on: (self textOf: aValue) ]
]

{ #category : 'templates' }
JinjaRun >> moduleOf: aTemplate [
	"Answer what a template that knows nothing of this one exports."

	^ modules at: aTemplate ifAbsentPut: [ self moduleOf: aTemplate in: (aTemplate newContextIn: self data: Dictionary new) ]
]

{ #category : 'templates' }
JinjaRun >> moduleOf: aTemplate in: aContext [

	^ JinjaModule of: aTemplate context: aContext text: (self textOf: aTemplate in: aContext)
]

{ #category : 'limits' }
JinjaRun >> nest: aBlock [
	"Evaluate the block one level deeper. An error leaves the level as it is, because nothing goes on after it."

	| value |
	depth >= limits maximumDepth ifTrue: [ JinjaRecursionError signal: 'maximum recursion depth exceeded' ].
	depth := depth + 1.
	value := aBlock value.
	depth := depth - 1.
	^ value
]

{ #category : 'values' }
JinjaRun >> nextOf: anIterator that: aBlock [
	"Answer the next element for which the block is true, or JinjaMissing."

	anIterator do: [ :each |
			self tick.
			(aBlock value: each) ifTrue: [ ^ each ] ].
	^ JinjaMissing
]

{ #category : 'accessing' }
JinjaRun >> output [

	^ output
]

{ #category : 'private' }
JinjaRun >> pairFrom: aValue at: anIndex [
	"Answer the key and the value that an element of a list gives to a dictionary."

	| values |
	(aValue jinjaType isIterable: aValue) ifFalse: [
		JinjaTypeError signal: ('cannot convert dictionary update sequence element #{1} to a sequence' format: { anIndex }) ].
	values := self arrayFrom: aValue.
	values size = 2 ifFalse: [
			JinjaValueError signal: ('dictionary update sequence element #{1} has length {2}; 2 is required' format: {
						 anIndex.
						 values size }) ].
	^ values
]

{ #category : 'running' }
JinjaRun >> perform: aRoutine context: aContext outer: aFrameOrNil [

	^ self enter: aRoutine do: [ aRoutine runIn: (aRoutine frameIn: self context: aContext outer: aFrameOrNil) ]
]

{ #category : 'accessing' }
JinjaRun >> positionOf: aNode [
	"Answer where the node is, in the words of Jinja."

	^ template name ifNil: [ 'line {1}' format: { aNode lineNumber } ] ifNotNil: [ :name |
			  'line {1} in {2}' format: {
					  aNode lineNumber.
					  (JinjaText quote: name) } ]
]

{ #category : 'values' }
JinjaRun >> print: aSize elementsOn: aStream using: aBlock [
	"Write so many elements with commas between them. The block writes the element at an index, from 1."

	| start |
	1 to: aSize do: [ :index |
			index > 1 ifTrue: [ aStream nextPutAll: ', ' ].
			start := aStream position.
			aBlock value: index.
			self tick.
			self checkPositionOf: aStream.
			self checkSize: aStream position - start ]
]

{ #category : 'values' }
JinjaRun >> print: aValue on: aStream [

	self tick.
	aValue jinjaType print: aValue on: aStream in: self
]

{ #category : 'values' }
JinjaRun >> printAll: elements on: aStream using: aBlock [
	"Write the elements with commas between them."

	self print: elements size elementsOn: aStream using: [ :index | aBlock value: (elements at: index) ]
]

{ #category : 'values' }
JinjaRun >> printOf: aValue [
	"Answer what `repr` does."

	^ String streamContents: [ :stream | self print: aValue on: stream ]
]

{ #category : 'values' }
JinjaRun >> printing: aValue on: aStream recursive: aString do: aBlock [
	"A collection that is inside of itself is written as the string."

	(printed anySatisfy: [ :each | each == aValue ]) ifTrue: [ ^ aStream nextPutAll: aString ].
	printed addLast: aValue.
	self nest: aBlock.
	printed removeLast
]

{ #category : 'running' }
JinjaRun >> render: aTemplate in: aContext [
	"Answer the text of the template."

	context := aContext.
	template := aTemplate.
	lineNumber := 1.
	^ self locateErrorsIn: [ self textOf: aTemplate in: aContext ]
]

{ #category : 'initialization' }
JinjaRun >> reset [

	output := JinjaOutput limit: limits maximumSize.
	outermost := nil.
	marks := OrderedCollection new.
	printed := OrderedCollection new.
	modules := IdentityDictionary new.
	depth := 0.
	deadline := Time millisecondClockValue + limits duration asMilliSeconds.
	maximumMemory := self usedMemory + limits maximumMemory
]

{ #category : 'initialization' }
JinjaRun >> setEnvironment: anEnvironment limits: aLimits [

	environment := anEnvironment.
	limits := aLimits.
	self reset
]

{ #category : 'accessing' }
JinjaRun >> sizeOf: aValue [

	^ aValue jinjaType sizeOf: aValue in: self
]

{ #category : 'elements' }
JinjaRun >> slice: aValue from: start to: stop by: step [

	^ aValue jinjaType
		  slice: aValue
		  from: start
		  to: stop
		  by: step
		  in: self
]

{ #category : 'values' }
JinjaRun >> softTextOf: aValue [
	"Answer the value when it is a string, safe or not, and its text otherwise."

	^ aValue jinjaType isText
		  ifTrue: [ aValue ]
		  ifFalse: [ self textOf: aValue ]
]

{ #category : 'comparing' }
JinjaRun >> sort: anArray by: aBlockOrNil reversed: aBoolean [
	"Answer a sorted array. The block answers what to compare of an element. Elements that are equal keep their order, also when the others are reversed."

	| pairs |
	pairs := anArray collect: [ :each |
			         self tick.
			         (aBlockOrNil ifNil: [ each asJinjaValue ] ifNotNil: [ aBlockOrNil value: each asJinjaValue ]) -> each ].
	pairs := aBoolean
		         ifTrue: [ ((JinjaSorter in: self) sort: pairs reversed) reversed ]
		         ifFalse: [ (JinjaSorter in: self) sort: pairs ].
	^ pairs collect: [ :each | each value ]
]

{ #category : 'accessing' }
JinjaRun >> template [

	^ template
]

{ #category : 'templates' }
JinjaRun >> templateFor: aValue [
	"Answer the template of the name. The value may also be a template."

	| type |
	type := aValue jinjaType.
	type isText ifTrue: [ ^ environment templateNamed: (self textOf: aValue) from: template ].
	type isUndefined ifTrue: [ aValue failIn: self ].
	^ aValue isJinjaTemplate
		  ifTrue: [ aValue ]
		  ifFalse: [ JinjaTypeError signal: 'the name of a template is a string, not ' , (type nameOf: aValue) ]
]

{ #category : 'values' }
JinjaRun >> textOf: aValue [

	self tick.
	^ aValue jinjaType textOf: aValue in: self
]

{ #category : 'running' }
JinjaRun >> textOf: aTemplate in: aContext [

	^ self capture: [ self perform: aTemplate root context: aContext outer: nil ]
]

{ #category : 'limits' }
JinjaRun >> tick [
	"Something that a template can repeat is about to be done. It must end soon by itself, because nothing stops it."

	Time millisecondClockValue > deadline ifTrue: [
		JinjaLimitError signal: ('the rendering takes more than {1}' format: { limits duration humanReadablePrintString }) ].
	self usedMemory > maximumMemory ifTrue: [ self checkMemory ]
]

{ #category : 'elements' }
JinjaRun >> undefinedNamed: aString [

	^ environment undefinedClass named: aString
]

{ #category : 'values' }
JinjaRun >> unpack: aValue into: aSize [
	"Answer the elements for so many names."

	| values |
	(aValue class == JinjaTuple and: [ aValue size = aSize ]) ifTrue: [ ^ aValue ].
	(aValue jinjaType isIterable: aValue) ifFalse: [
		JinjaTypeError signal: ('cannot unpack non-iterable {1} object' format: { (aValue jinjaType nameOf: aValue) }) ].
	values := self arrayFrom: aValue.
	values size < aSize ifTrue: [
			JinjaValueError signal: ('not enough values to unpack (expected {1}, got {2})' format: {
						 aSize.
						 values size }) ].
	values size > aSize ifTrue: [ JinjaValueError signal: ('too many values to unpack (expected {1})' format: { aSize }) ].
	^ values
]

{ #category : 'elements' }
JinjaRun >> unsafeAttribute: aString of: aValue [
	"Answer an undefined value that signals a security error when the template uses it."

	^ environment undefinedClass
		  hint: ('access to attribute {1} of {2} object is unsafe.' format: {
					   (JinjaText quote: aString).
					   (JinjaText quote: (aValue jinjaType nameOf: aValue)) })
		  object: aValue
		  name: aString
		  errorClass: JinjaSecurityError
]

{ #category : 'limits' }
JinjaRun >> usedMemory [
	"Answer how many bytes the old objects of the image take, and those not collected yet. The virtual machine gives both numbers at once."

	| virtualMachine |
	virtualMachine := Smalltalk vm.
	^ (virtualMachine parameterAt: 1) - (virtualMachine parameterAt: 54)
]

{ #category : 'writing' }
JinjaRun >> write: aString [

	output write: aString
]

{ #category : 'writing' }
JinjaRun >> writeValue: aValue [
	"Write what a `call` or a `filter` block gives. Jinja does not make a string of it."

	| type |
	type := aValue jinjaType.
	type isText
		ifTrue: [ output write: (self textOf: aValue) ]
		ifFalse: [ output fail: ('sequence item 0: expected str instance, {1} found' format: { (type nameOf: aValue) }) ]
]
