"
I am `{% for item in items if item.price %}...{% else %}...{% endfor %}`.
"
Class {
	#name : 'JinjaForNode',
	#superclass : 'JinjaStatementNode',
	#instVars : [
		'target',
		'iterable',
		'body',
		'otherwise',
		'test',
		'isRecursive',
		'loopIndex',
		'loads',
		'indexes',
		'otherwiseLoads',
		'otherwiseIndexes',
		'routine',
		'testRoutine',
		'testTarget',
		'isEscaping',
		'isVolatile'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaForNode >> analyzeIn: aSymbols [

	target declareIn: aSymbols.
	body do: [ :each | each gatherIn: aSymbols ]
]

{ #category : 'binding' }
JinjaForNode >> bindIn: aScope [

	| scope |
	self allNodesDo: [ :each |
			(each isAssignmentTo: 'loop') ifTrue: [
				aScope error: 'Can''t assign to special loop variable in for-loop target' at: each class: JinjaAssertionError ] ].
	iterable := iterable bindIn: aScope.
	self bindTestIn: aScope.
	isEscaping := aScope isEscaping.
	isVolatile := aScope isVolatile.
	isRecursive ifTrue: [ routine := (JinjaRoutine named: 'loop' in: aScope routine) template: aScope routine template ].
	scope := aScope innerIn: (routine ifNil: [ aScope routine ]).
	scope
		isLoop: true;
		allowsBreak: true.
	self needsLoopVariable ifTrue: [ loopIndex := (scope symbols declare: 'loop') index ].
	self analyzeIn: scope symbols.
	self bindOtherwiseIn: (aScope innerIn: scope routine).
	loads := scope symbols loads.
	target := target bindTargetIn: scope.
	body := scope bindAll: body.
	indexes := scope symbols indexes.
	^ { self }
]

{ #category : 'binding' }
JinjaForNode >> bindOtherwiseIn: aScope [

	otherwise do: [ :each | each gatherIn: aScope symbols ].
	otherwiseLoads := aScope symbols loads.
	otherwise := aScope bindAll: otherwise.
	otherwiseIndexes := aScope symbols indexes
]

{ #category : 'binding' }
JinjaForNode >> bindTestIn: aScope [

	| scope |
	test ifNil: [ ^ self ].
	testRoutine := (JinjaRoutine named: 'condition' in: aScope routine) template: aScope routine template.
	scope := aScope innerIn: testRoutine.
	target declareIn: scope symbols.
	test gatherIn: scope symbols.
	testRoutine loads: scope symbols loads.
	testTarget := target bindTargetIn: scope.
	test := test bindIn: scope
]

{ #category : 'accessing' }
JinjaForNode >> body [

	^ body
]

{ #category : 'accessing' }
JinjaForNode >> body: anObject [

	body := anObject
]

{ #category : 'enumerating' }
JinjaForNode >> childrenDo: aBlock [

	aBlock value: target.
	aBlock value: iterable.
	body do: aBlock.
	otherwise do: aBlock.
	test ifNotNil: [ aBlock value: test ]
]

{ #category : 'binding' }
JinjaForNode >> gatherIn: aSymbols [
	"The rest belongs to the scope of the loop."

	iterable gatherIn: aSymbols
]

{ #category : 'accessing' }
JinjaForNode >> isRecursive [

	^ isRecursive
]

{ #category : 'accessing' }
JinjaForNode >> isRecursive: anObject [

	isRecursive := anObject
]

{ #category : 'accessing' }
JinjaForNode >> iterable [

	^ iterable
]

{ #category : 'accessing' }
JinjaForNode >> iterable: anObject [

	iterable := anObject
]

{ #category : 'private' }
JinjaForNode >> iteratorOver: values from: aFrame [

	| run source frame |
	run := aFrame run.
	test ifNil: [ ^ run iteratorOf: values ].
	frame := testRoutine frameIn: run context: aFrame context outer: aFrame.
	^ JinjaGenerator on: [
			  source ifNil: [
					  source := run iteratorOf: values.
					  frame loadAll: testRoutine loads ].
			  source nextThat: [ :each |
					  testTarget store: each in: frame.
					  run isTrue: (test valueIn: frame) ] ]
]

{ #category : 'running' }
JinjaForNode >> loopOver: values depth: anInteger in: aFrame from: outerFrame [

	| run iterator loop item signal isUnused |
	run := aFrame run.
	iterator := self iteratorOver: values from: outerFrame.
	loopIndex ifNotNil: [
			iterator := loop := JinjaLoop
				                    over: iterator
				                    of: (test ifNil: [ values ] ifNotNil: [ JinjaMissing ])
				                    node: self
				                    frame: outerFrame
				                    depth: anInteger ].
	isUnused := true.
	[ signal ~~ #break and: [ (item := iterator next) ~~ JinjaMissing ] ] whileTrue: [
			run tick.
			loop ifNotNil: [ aFrame at: loopIndex put: loop ].
			target store: item in: aFrame.
			aFrame loadAll: loads.
			aFrame loopVariables: nil.
			signal := aFrame runAll: body.
			signal ifNil: [ isUnused := false ] ].
	aFrame clear: indexes.
	(isUnused and: [ otherwise isNotEmpty ]) ifFalse: [ ^ nil ].
	aFrame loadAll: otherwiseLoads.
	signal := aFrame runAll: otherwise.
	aFrame clear: otherwiseIndexes.
	^ signal
]

{ #category : 'testing' }
JinjaForNode >> needsLoopVariable [

	^ isRecursive or: [
		  (JinjaNode undeclared: #( 'loop' ) in: body) isNotEmpty or: [
			  self anyNode: [ :each | each isNamedBlock and: [ each isScoped ] ] ] ]
]

{ #category : 'accessing' }
JinjaForNode >> otherwise [

	^ otherwise
]

{ #category : 'accessing' }
JinjaForNode >> otherwise: anObject [

	otherwise := anObject
]

{ #category : 'running' }
JinjaForNode >> runIn: aFrame [

	| values run |
	run := aFrame run.
	run lineNumber: lineNumber.
	values := iterable valueIn: aFrame.
	routine ifNil: [
			^ self
				  loopOver: values
				  depth: 0
				  in: aFrame
				  from: aFrame ].
	run write: (self textOf: values depth: 0 from: aFrame).
	^ nil
]

{ #category : 'accessing' }
JinjaForNode >> target [

	^ target
]

{ #category : 'accessing' }
JinjaForNode >> target: anObject [

	target := anObject
]

{ #category : 'accessing' }
JinjaForNode >> test [

	^ test
]

{ #category : 'accessing' }
JinjaForNode >> test: anObject [

	test := anObject
]

{ #category : 'running' }
JinjaForNode >> textOf: values depth: anInteger from: aFrame [
	"Answer the text of a recursive loop over the values. The frame is the one that the loop is written in."

	| run |
	run := aFrame run.
	^ run capture: [
			  run enter: routine do: [
					  self
						  loopOver: values
						  depth: anInteger
						  in: (routine frameIn: run context: aFrame context outer: aFrame)
						  from: aFrame ] ]
]

{ #category : 'running' }
JinjaForNode >> valueOf: values depth: anInteger from: aFrame [
	"Answer what `loop(values)` gives to a template."

	| text |
	text := self textOf: values depth: anInteger from: aFrame.
	^ (isVolatile
		   ifTrue: [ aFrame escapes ]
		   ifFalse: [ isEscaping ])
		  ifTrue: [ JinjaMarkup on: text ]
		  ifFalse: [ text ]
]
