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
JinjaExpressionTemplate >> nodeFrom: aParser [
	"Make a template that sets one variable to the value of the expression."

	| node body |
	node := aParser parseLoneExpression.
	body := (JinjaAssignNode at: node)
		        target: ((JinjaNameNode at: node)
				         name: 'result';
				         mode: #store;
				         yourself);
		        node: node;
		        yourself.
	^ (JinjaTemplateNode at: node) body: { body }
]
