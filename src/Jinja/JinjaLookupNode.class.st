"
I am the use of a filter or a test, which the environment finds by its name.
"
Class {
	#name : 'JinjaLookupNode',
	#superclass : 'JinjaInvocationNode',
	#instVars : [
		'name'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaLookupNode >> bindIn: aScope [

	| direct |
	self bindPartsIn: aScope.
	function := aScope binder environment functionNamed: name of: self kind.
	function ifNil: [
			aScope isSoft ifFalse: [
					aScope
						error: ('No {1} named {2}.' format: {
									 self kindName.
									 (JinjaText quote: name) })
						at: self
						class: JinjaAssertionError ].
			^ self ].
	direct := self directNode.
	^ (function canFold and: [ aScope isVolatile not ])
		  ifTrue: [ direct foldedIn: aScope ]
		  ifFalse: [ direct ]
]

{ #category : 'binding' }
JinjaLookupNode >> directNode [
	"Answer a node that sends the message at once, or myself when the arguments are only known during the rendering, or are wrong."

	| nodes |
	(node isNil or: [ function isBuiltin not or: [ moreArguments isNotNil or: [ moreKeywords isNotNil ] ] ]) ifTrue: [ ^ self ].
	nodes := [ function bind: { node } , arguments keywords: keywords ]
		         on: JinjaTypeError
		         do: [ ^ self ].
	function isFixed ifFalse: [ ^ self ].
	^ (self directNodeClass at: self)
		  selector: function selector;
		  arguments: (nodes collect: [ :each |
						   (each isKindOf: JinjaNode)
							   ifTrue: [ each ]
							   ifFalse: [ (JinjaConstantNode at: self) value: each ] ]);
		  yourself
]

{ #category : 'accessing' }
JinjaLookupNode >> directNodeClass [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JinjaLookupNode >> kind [
	"Answer the message that gives an environment's functions of my kind."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JinjaLookupNode >> name [

	^ name
]

{ #category : 'accessing' }
JinjaLookupNode >> name: aString [

	name := aString
]

{ #category : 'evaluating' }
JinjaLookupNode >> valueIn: aFrame [

	| values |
	values := { (node valueIn: aFrame) } , (self argumentsIn: aFrame).
	function ifNil: [
			JinjaRuntimeError signal: ('No {1} named {2} found.' format: {
						 self kindName.
						 (JinjaText quote: name) }) ].
	^ function call: values keywords: (self keywordsIn: aFrame) in: aFrame
]

{ #category : 'binding' }
JinjaLookupNode >> withSource: aNode [
	"Answer me, with the node as the value that the first of my filters gets."

	node := node ifNil: [ aNode ] ifNotNil: [ node withSource: aNode ]
]
