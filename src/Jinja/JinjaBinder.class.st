"
I prepare the nodes of a template, once, so that it can be rendered many times. I follow `jinja2.compiler.CodeGenerator`, which writes a Python function at each place where I make a `JinjaRoutine`.

I give each name its place in a frame, look up filters and tests, compute what is constant, and leave out what can never be written.

```smalltalk
| environment binder |
environment := JinjaEnvironment new.
binder := JinjaBinder on: environment template: nil source: '{{ 1 + 2 }}'.
binder bind: (JinjaParser on: '{{ 1 + 2 }}') parse.
binder root class. ""JinjaRoutine""
```
"
Class {
	#name : 'JinjaBinder',
	#superclass : 'Object',
	#instVars : [
		'environment',
		'template',
		'source',
		'root',
		'blocks',
		'extendsCount',
		'hasKnownExtends',
		'foldingFrame',
		'neededNames'
	],
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'instance creation' }
JinjaBinder class >> on: anEnvironment template: aTemplateOrNil source: aString [

	^ self new setEnvironment: anEnvironment template: aTemplateOrNil source: aString
]

{ #category : 'binding' }
JinjaBinder >> bind: aTemplateNode [
	"Make the routines of the template and of its blocks. The nodes change."

	| nodes |
	nodes := self blockNodesIn: aTemplateNode.
	root := self routineNamed: nil.
	self bindRootFrom: aTemplateNode.
	nodes do: [ :each | self bindBlock: each ]
]

{ #category : 'private' }
JinjaBinder >> bindBlock: aBlockNode [

	| routine scope |
	routine := self routineNamed: aBlockNode name.
	scope := self scopeFor: routine.
	scope isBlock: true.
	self declareSpecialNames: #( 'self' 'super' ) of: aBlockNode body in: scope.
	aBlockNode analyzeIn: scope symbols.
	routine
		loads: scope loads;
		body: (scope bindAll: aBlockNode body).
	blocks at: aBlockNode name put: routine
]

{ #category : 'private' }
JinjaBinder >> bindRootFrom: aTemplateNode [

	| scope |
	scope := self scopeFor: root.
	scope
		isTopLevel: true;
		isRootLevel: true;
		checksExtends: (aTemplateNode anyNode: [ :each | each isExtends ]).
	self declareSpecialNames: #( 'self' ) of: aTemplateNode body in: scope.
	aTemplateNode analyzeIn: scope symbols.
	root
		loads: scope loads;
		body: (scope bindAll: aTemplateNode body)
]

{ #category : 'private' }
JinjaBinder >> blockNodesIn: aNode [

	| nodes names |
	nodes := OrderedCollection new.
	names := JinjaNameSet new.
	aNode allNodesDo: [ :each |
			each isNamedBlock ifTrue: [
					(names includes: each name) ifTrue: [
							JinjaAssertionError
								signal: ('block {1} defined twice' format: { (JinjaText quote: each name) })
								line: each lineNumber
								template: self templateName
								source: source ].
					names add: each name.
					nodes add: each ] ].
	^ nodes
]

{ #category : 'accessing' }
JinjaBinder >> blocks [

	^ blocks
]

{ #category : 'private' }
JinjaBinder >> declareSpecialNames: names of: nodes in: aScope [

	| used |
	used := JinjaNode undeclared: names in: nodes.
	(used includes: 'self') ifTrue: [ aScope routine selfIndex: (aScope symbols declare: 'self') index ].
	(used includes: 'super') ifTrue: [ aScope routine superIndex: (aScope symbols declare: 'super') index ]
]

{ #category : 'accessing' }
JinjaBinder >> environment [

	^ environment
]

{ #category : 'accessing' }
JinjaBinder >> extendsCount [

	^ extendsCount
]

{ #category : 'computing' }
JinjaBinder >> foldingFrameEscaping: aBoolean [
	"Answer a frame to compute a constant in."

	foldingFrame ifNil: [ foldingFrame := self newFoldingFrame ].
	foldingFrame run reset.
	foldingFrame context escaping isActive: aBoolean.
	^ foldingFrame
]

{ #category : 'accessing' }
JinjaBinder >> hasKnownExtends [

	^ hasKnownExtends
]

{ #category : 'computing' }
JinjaBinder >> isTrue: aConstantNode [
	"The constant has been computed before, so this takes no longer than that did, and gets a time of its own."

	| frame |
	frame := self newFoldingFrame.
	^ frame run isTrue: (aConstantNode valueIn: frame)
]

{ #category : 'accessing' }
JinjaBinder >> neededNames [
	"The names that some part of the template reads from the context."

	^ neededNames
]

{ #category : 'computing' }
JinjaBinder >> newFoldingFrame [

	| run |
	run := JinjaFoldingRun in: environment limits: environment limits forConstants.
	run context: (JinjaContext
			 in: run
			 name: self templateName
			 parent: Dictionary new
			 escaping: (JinjaEscaping active: false)).
	^ run frame
]

{ #category : 'accessing' }
JinjaBinder >> noteExtendsIn: aScope [
	"An `extends` has been found. When it is not inside of a condition, nothing after it can be written."

	aScope isRootLevel ifTrue: [ hasKnownExtends := true ].
	extendsCount := extendsCount + 1
]

{ #category : 'accessing' }
JinjaBinder >> root [
	"Answer the routine of the template outside of its blocks."

	^ root
]

{ #category : 'private' }
JinjaBinder >> routineNamed: aStringOrNil [

	^ (JinjaRoutine named: aStringOrNil in: nil) template: template
]

{ #category : 'private' }
JinjaBinder >> scopeFor: aRoutine [

	^ (JinjaScope in: aRoutine binder: self) isEscaping: (environment escapesTemplateNamed: self templateName)
]

{ #category : 'initialization' }
JinjaBinder >> setEnvironment: anEnvironment template: aTemplateOrNil source: aString [

	environment := anEnvironment.
	template := aTemplateOrNil.
	source := aString.
	blocks := JinjaNameDictionary new.
	neededNames := JinjaNameSet new.
	extendsCount := 0.
	hasKnownExtends := false
]

{ #category : 'accessing' }
JinjaBinder >> source [

	^ source
]

{ #category : 'accessing' }
JinjaBinder >> template [

	^ template
]

{ #category : 'accessing' }
JinjaBinder >> templateName [

	^ template ifNotNil: [ template name ]
]
