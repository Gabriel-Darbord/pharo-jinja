"
I am an operator, a filter, a test, a call, or something else that Jinja tries to compute before a template is rendered, together with all that is inside of me.

So an error that Jinja finds while it tries, such as a list as the key of a dictionary, is an error of the template when it is inside of me, as in `{[1]: 2} | length`. Anywhere else, as in `{{ {[1]: 2} }}`, it is one of the rendering. My `JinjaScope` knows the difference.
"
Class {
	#name : 'JinjaComputedNode',
	#superclass : 'JinjaExpressionNode',
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'binding' }
JinjaComputedNode >> bindComputedIn: aScope [
	"Answer the node to use instead of me, as `bindIn:` does."

	self subclassResponsibility
]

{ #category : 'binding' }
JinjaComputedNode >> bindIn: aScope [

	^ aScope computing: [ :scope | self bindComputedIn: scope ]
]
