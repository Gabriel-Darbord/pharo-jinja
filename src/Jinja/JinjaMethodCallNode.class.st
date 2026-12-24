"
I call a method of a value, as in `text.upper()`. My node is the receiver.

Python makes an object for the method first and calls it then. I do both in one step where I can, and that object is only made where a template asks for it, as in `{% set shout = text.upper %}`.
"
Class {
	#name : 'JinjaMethodCallNode',
	#superclass : 'JinjaCallNode',
	#instVars : [
		'name'
	],
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'running' }
JinjaMethodCallNode >> apply: aValue with: values keywords: named in: aFrame [

	| result |
	result := aValue jinjaType
		          callMethod: name
		          of: aValue
		          with: values
		          keywords: named
		          in: aFrame.
	result == JinjaMissing ifFalse: [ ^ result ].
	^ self
		  call: (aFrame run attribute: name of: aValue)
		  with: values
		  keywords: named
		  in: aFrame
]

{ #category : 'binding' }
JinjaMethodCallNode >> bindIn: aScope [
	"My parts are bound already."

	
]

{ #category : 'private' }
JinjaMethodCallNode >> functionIn: aFrame [
	"Answer the value that has the method. One without a value fails already here, as in Python, and not after its arguments."

	| value |
	value := node valueIn: aFrame.
	value jinjaType isUndefined ifTrue: [ aFrame run attribute: name of: value ].
	^ value
]

{ #category : 'accessing' }
JinjaMethodCallNode >> name [

	^ name
]

{ #category : 'initialization' }
JinjaMethodCallNode >> setFrom: aCallNode attribute: anAttributeNode [

	node := anAttributeNode node.
	name := anAttributeNode attribute.
	arguments := aCallNode arguments.
	keywords := aCallNode keywords.
	moreArguments := aCallNode moreArguments.
	moreKeywords := aCallNode moreKeywords.
	seesLoop := aCallNode seesLoop.
	seesBlock := aCallNode seesBlock
]
