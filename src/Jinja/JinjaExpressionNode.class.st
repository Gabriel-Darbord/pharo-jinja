"
I am a node that has a value, which `valueIn:` answers.

When everything I need is known before the template runs, `boundIn:` answers a JinjaConstantNode in my place.
"
Class {
	#name : 'JinjaExpressionNode',
	#superclass : 'JinjaNode',
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaExpressionNode >> attributeNode [
	"Answer the node that looks up an attribute when I do nothing else, or nil."

	^ nil
]

{ #category : 'binding' }
JinjaExpressionNode >> beRepeated [
	"I am a part of a constant that is computed again for each rendering."

	self childrenDo: [ :each | each beRepeated ]
]

{ #category : 'binding' }
JinjaExpressionNode >> bindIn: aScope [
	"Answer the node to use instead of me: my value when I am constant, otherwise me or a node that is faster."

	self subclassResponsibility
]

{ #category : 'binding' }
JinjaExpressionNode >> foldedIn: aScope [

	^ self hasConstantParts
		  ifTrue: [ aScope fold: self ]
		  ifFalse: [ self ]
]

{ #category : 'testing' }
JinjaExpressionNode >> hasConstantParts [

	self childrenDo: [ :each | each isConstant ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'binding' }
JinjaExpressionNode >> subscriptOf: aNode at: aToken [
	"Answer the node for `aNode[me]`."

	^ (JinjaItemNode at: aToken)
		  node: aNode;
		  argument: self;
		  yourself
]

{ #category : 'running' }
JinjaExpressionNode >> valueIn: aFrame [

	self subclassResponsibility
]
