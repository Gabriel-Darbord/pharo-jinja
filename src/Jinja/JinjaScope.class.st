"
I know where in the template the node is that is being prepared: in a loop, in a block, at the top, in a part that is escaped or not.

- `isEscaping` says that values are escaped here, and `isVolatile` that this is only known while the template is rendered.
- `isTopLevel` says that what is set here is seen by other templates, and `isRootLevel` that no condition is around either.
- `checksExtends` says that nothing is written here once the template extends another one.
- `isSoft` says that the part may never run, so that an unknown filter is only an error if it does.
- `isComputing` says that Jinja tries to compute the part before the template is rendered. `faults` then holds the errors that this finds, until the end of the expression.
"
Class {
	#name : 'JinjaScope',
	#superclass : 'Object',
	#instVars : [
		'binder',
		'symbols',
		'isEscaping',
		'isVolatile',
		'isTopLevel',
		'isRootLevel',
		'isLoop',
		'isBlock',
		'isSoft',
		'checksExtends',
		'allowsBreak',
		'isComputing',
		'faults'
	],
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'instance creation' }
JinjaScope class >> in: aRoutine binder: aBinder [

	^ self new
		  binder: aBinder;
		  symbols: (JinjaSymbols in: aRoutine);
		  yourself
]

{ #category : 'binding' }
JinjaScope >> accessTo: aString from: aNode [
	"Answer the node that reads the variable."

	| variable distance |
	variable := symbols variableNamed: aString.
	distance := variable distanceFrom: self routine.
	distance = 0 ifTrue: [
			^ (JinjaLocalNode at: aNode)
				  name: aString;
				  index: variable index;
				  yourself ].
	^ (JinjaOuterNode at: aNode)
		  name: aString;
		  index: variable index;
		  distance: distance;
		  yourself
]

{ #category : 'accessing' }
JinjaScope >> allowsBreak [

	^ allowsBreak
]

{ #category : 'accessing' }
JinjaScope >> allowsBreak: anObject [

	allowsBreak := anObject
]

{ #category : 'private' }
JinjaScope >> beComputing [

	isComputing := true.
	self collectFaults
]

{ #category : 'initialization' }
JinjaScope >> beInner [

	isTopLevel := isRootLevel := isLoop := isBlock := isSoft := false
]

{ #category : 'binding' }
JinjaScope >> bindAll: nodes [
	"Answer the nodes to run, without those that can never write anything."

	| bound |
	bound := OrderedCollection new.
	nodes do: [ :each |
			bound addAll: (each bindIn: self).
			(bound isNotEmpty and: [ bound last endsBody ]) ifTrue: [ ^ bound asArray ] ].
	^ bound asArray
]

{ #category : 'accessing' }
JinjaScope >> binder [

	^ binder
]

{ #category : 'accessing' }
JinjaScope >> binder: anObject [

	binder := anObject
]

{ #category : 'binding' }
JinjaScope >> capturedFor: aNode [
	"Answer the node that reads the text that a body has written."

	^ (JinjaCapturedNode at: aNode)
		  index: (self hiddenIndexNamed: 'text');
		  isEscaping: isEscaping;
		  isVolatile: isVolatile;
		  yourself
]

{ #category : 'computing' }
JinjaScope >> checkConstants: nodes with: aBlock [
	"Evaluate the block with the value of each node and with the run, up to the first node that is not constant. Answer whether there was no error in the block. Jinja computes some of them before the template is rendered, and then the error is one of the template. What takes too much is left for the rendering."

	nodes do: [ :each |
			| frame value |
			each isConstant ifFalse: [ ^ true ].
			frame := binder foldingFrameEscaping: isEscaping.
			value := [ each valueIn: frame ]
				         on: JinjaError
				         do: [ ^ true ].
			[
				[ aBlock value: value value: frame run ]
					on: JinjaLimitError
					do: [ ^ true ] ]
				on: JinjaError
				do: [ :error |
						(isComputing and: [ isVolatile not ]) ifTrue: [ faults noteComputed: error ].
						^ false ] ].
	^ true
]

{ #category : 'accessing' }
JinjaScope >> checksExtends [

	^ checksExtends
]

{ #category : 'accessing' }
JinjaScope >> checksExtends: anObject [

	checksExtends := anObject
]

{ #category : 'private' }
JinjaScope >> collectFaults [

	faults := JinjaFaults new
]

{ #category : 'computing' }
JinjaScope >> computing: aBlock [
	"Evaluate the block with a scope for a part that Jinja tries to compute before the rendering, and answer its value."

	| scope value |
	isComputing ifTrue: [ ^ aBlock value: self ].
	scope := self copy.
	scope beComputing.
	value := aBlock value: scope.
	scope faults first ifNotNil: [ :error | self failWith: error ].
	^ value
]

{ #category : 'private' }
JinjaScope >> constantTextOf: aNode [

	| frame value finalize |
	aNode isConstant ifFalse: [ ^ nil ].
	finalize := binder environment finalizeBlock.
	(finalize isNotNil and: [ finalize wantsContext ]) ifTrue: [ ^ nil ].
	frame := binder foldingFrameEscaping: isEscaping.
	^ [
		  value := aNode valueIn: frame.
		  isEscaping ifTrue: [ value := frame run escape: value ].
		  finalize ifNotNil: [ value := finalize call: { value } keywords: #(  ) in: frame ].
		  frame run textOf: value ]
		  on: JinjaError
		  do: [ nil ]
]

{ #category : 'errors' }
JinjaScope >> error: aString at: aNode [

	self error: aString at: aNode class: JinjaSyntaxError
]

{ #category : 'errors' }
JinjaScope >> error: aString at: aNode class: anErrorClass [

	anErrorClass
		signal: aString
		line: aNode lineNumber
		template: binder templateName
		source: binder source
]

{ #category : 'errors' }
JinjaScope >> failWith: anError [
	"Signal the error, or keep it when the expression around can still have a value without the part that is wrong."

	faults ifNil: [ anError signal ] ifNotNil: [ faults noteComputed: anError ]
]

{ #category : 'private' }
JinjaScope >> faults [

	^ faults
]

{ #category : 'computing' }
JinjaScope >> fold: aNode [
	"Compute an expression whose parts are constant. When that fails, it must fail while the template is rendered, so the node stays."

	| frame value type canFold canRepeat |
	frame := binder foldingFrameEscaping: isEscaping.
	[
		value := aNode valueIn: frame.
		type := value jinjaType.
		canFold := type canFold: value in: frame run.
		canRepeat := canFold not and: [ type canRepeat: value in: frame run ] ]
		on: JinjaError
		do: [ ^ aNode ].
	canFold ifTrue: [ ^ (JinjaConstantNode at: aNode) value: value ].
	canRepeat ifTrue: [ aNode beRepeated ].
	^ (JinjaRepeatedNode at: aNode) node: aNode
]

{ #category : 'accessing' }
JinjaScope >> hiddenIndexNamed: aString [
	"Answer a place that no name in a template can reach."

	^ (self routine variableNamed: (String streamContents: [ :stream | stream << '<' << aString << '>' ]) level: symbols level) index
]

{ #category : 'accessing' }
JinjaScope >> indexOf: aString [
	"Answer the place of a variable that this routine has itself."

	^ (symbols variableNamed: aString) index
]

{ #category : 'initialization' }
JinjaScope >> initialize [

	super initialize.
	isEscaping := isVolatile := checksExtends := allowsBreak := isComputing := false.
	self beInner
]

{ #category : 'accessing' }
JinjaScope >> inner [

	^ self innerIn: self routine
]

{ #category : 'accessing' }
JinjaScope >> innerIn: aRoutine [
	"Answer a scope inside of me. When its routine is another one, no loop around can be left from there."

	self routine == aRoutine ifTrue: [
			^ self copy
				  beInner;
				  symbols: (symbols innerIn: aRoutine);
				  yourself ].
	^ self copy
		  beInner;
		  symbols: (symbols innerIn: aRoutine);
		  allowsBreak: false;
		  yourself
]

{ #category : 'accessing' }
JinjaScope >> isBlock [

	^ isBlock
]

{ #category : 'accessing' }
JinjaScope >> isBlock: anObject [

	isBlock := anObject
]

{ #category : 'accessing' }
JinjaScope >> isEscaping [

	^ isEscaping
]

{ #category : 'accessing' }
JinjaScope >> isEscaping: anObject [

	isEscaping := anObject
]

{ #category : 'accessing' }
JinjaScope >> isLoop [

	^ isLoop
]

{ #category : 'accessing' }
JinjaScope >> isLoop: anObject [

	isLoop := anObject
]

{ #category : 'accessing' }
JinjaScope >> isRootLevel [

	^ isRootLevel
]

{ #category : 'accessing' }
JinjaScope >> isRootLevel: anObject [

	isRootLevel := anObject
]

{ #category : 'accessing' }
JinjaScope >> isSoft [

	^ isSoft
]

{ #category : 'accessing' }
JinjaScope >> isSoft: anObject [

	isSoft := anObject
]

{ #category : 'accessing' }
JinjaScope >> isTopLevel [

	^ isTopLevel
]

{ #category : 'accessing' }
JinjaScope >> isTopLevel: anObject [

	isTopLevel := anObject
]

{ #category : 'accessing' }
JinjaScope >> isVolatile [

	^ isVolatile
]

{ #category : 'accessing' }
JinjaScope >> isVolatile: anObject [

	isVolatile := anObject
]

{ #category : 'binding' }
JinjaScope >> loads [
	"Answer what a frame has to do when the scope begins. The names that come from the context are what the template needs."

	| loads |
	loads := symbols loads.
	loads do: [ :each | each contextName ifNotNil: [ :name | binder neededNames add: name ] ].
	^ loads
]

{ #category : 'errors' }
JinjaScope >> noteUnknown: aString at: aNode [
	"There is no filter or test for the node. That is no error here when the part may never run."

	isSoft ifTrue: [ ^ self ].
	faults noteUnknown: ([ self error: aString at: aNode class: JinjaAssertionError ]
			 on: JinjaAssertionError
			 do: [ :error | error ])
]

{ #category : 'binding' }
JinjaScope >> outputFor: aNode [
	"Bind the expression, and answer the node that writes its value, or its text when that is known already. An error in a part that the text does not need is none."

	| scope output |
	scope := self copy.
	scope collectFaults.
	output := self outputOf: (aNode bindIn: scope).
	output isData ifFalse: [ scope faults first ifNotNil: [ :error | error signal ] ].
	^ output
]

{ #category : 'binding' }
JinjaScope >> outputOf: aNode [
	"Answer the node that writes the value of an expression, or its text when that is known already."

	aNode isData ifTrue: [ ^ aNode ].
	^ (self constantTextOf: aNode) ifNil: [ self printerOf: aNode ] ifNotNil: [ :text | (JinjaDataNode at: aNode) text: text ]
]

{ #category : 'binding' }
JinjaScope >> printerOf: aNode [
	"Answer the node that writes the value of an expression."

	| class value |
	class := isVolatile
		         ifTrue: [ JinjaVolatilePrintNode ]
		         ifFalse: [
				         isEscaping
					         ifTrue: [ JinjaEscapedPrintNode ]
					         ifFalse: [ JinjaPrintNode ] ].
	value := binder environment finalizeBlock ifNil: [ aNode ] ifNotNil: [ (JinjaFinalizeNode at: aNode) node: aNode ].
	^ (class at: aNode) node: value
]

{ #category : 'private' }
JinjaScope >> publicationClass [

	isLoop ifTrue: [ ^ JinjaLoopPublication ].
	isBlock ifTrue: [ ^ JinjaBlockPublication ].
	^ isTopLevel
		  ifTrue: [ JinjaPublication ]
		  ifFalse: [ JinjaNoPublication ]
]

{ #category : 'binding' }
JinjaScope >> publicationOf: names [
	"Answer what makes the names known outside of the scope, once they are set."

	^ (names ifEmpty: [ JinjaNoPublication ] ifNotEmpty: [ self publicationClass ]) of: names in: self
]

{ #category : 'accessing' }
JinjaScope >> routine [

	^ symbols routine
]

{ #category : 'accessing' }
JinjaScope >> soft [
	"Answer a scope with the same variables, for what a condition decides on."

	^ self copy
		  isRootLevel: false;
		  isSoft: true;
		  yourself
]

{ #category : 'accessing' }
JinjaScope >> symbols [

	^ symbols
]

{ #category : 'accessing' }
JinjaScope >> symbols: anObject [

	symbols := anObject
]

{ #category : 'binding' }
JinjaScope >> unlessExtended: nodes [
	"Answer the nodes to run when this part of a template only counts without a parent."

	binder hasKnownExtends ifTrue: [ ^ #(  ) ].
	^ nodes collect: [ :each | (JinjaUnlessExtendedNode at: each) node: each ]
]

{ #category : 'accessing' }
JinjaScope >> variableNamed: aString [

	^ symbols variableNamed: aString
]

{ #category : 'accessing' }
JinjaScope >> visibleVariables [
	"Answer all variables that have been set here and around."

	^ symbols visibleVariables
]
