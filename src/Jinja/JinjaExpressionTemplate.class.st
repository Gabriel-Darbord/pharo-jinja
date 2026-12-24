"
I am the template that a JinjaExpression needs: it does nothing but give the value of the expression a name.
"
Class {
	#name : 'JinjaExpressionTemplate',
	#superclass : 'JinjaTemplate',
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'private' }
JinjaExpressionTemplate >> bind: aString [

	| parser node body |
	parser := JinjaParser on: aString syntax: environment syntax name: name.
	source := parser source.
	node := parser parseLoneExpression.
	body := (JinjaAssignNode at: node)
		        target: ((JinjaNameNode at: node)
				         name: 'result';
				         mode: #store;
				         yourself);
		        node: node;
		        yourself.
	self bindNode: ((JinjaTemplateNode at: node) body: { body })
]
