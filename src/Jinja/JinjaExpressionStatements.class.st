"
I add the tag `do`, which computes a value and writes nothing. Python calls me `jinja2.ext.do`.

```smalltalk
(JinjaEnvironment new
	addExtension: JinjaExpressionStatements new;
	templateFromString: '{% set a = [1] %}{% do a.append(2) %}{{ a }}') render.
	""'[1, 2]'""
```
"
Class {
	#name : 'JinjaExpressionStatements',
	#superclass : 'JinjaExtension',
	#category : 'Jinja-Extensions',
	#package : 'Jinja',
	#tag : 'Extensions'
}

{ #category : 'parsing' }
JinjaExpressionStatements >> parse: aParser [

	^ (JinjaExpressionStatementNode at: aParser advance) node: aParser parseTuple
]

{ #category : 'accessing' }
JinjaExpressionStatements >> tags [

	^ #( 'do' )
]
