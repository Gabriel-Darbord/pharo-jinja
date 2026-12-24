"
I add the tag `debug`, which writes the variables, the filters and the tests that a template can use. Python calls me `jinja2.ext.debug`.

```smalltalk
| environment |
environment := JinjaEnvironment new addExtension: JinjaDebugging new; yourself.
((environment templateFromString: '{% debug %}') render: { 'price' -> 5 }) includesSubstring: 'price'.
	""true""
```
"
Class {
	#name : 'JinjaDebugging',
	#superclass : 'JinjaExtension',
	#category : 'Jinja-Extensions',
	#package : 'Jinja',
	#tag : 'Extensions'
}

{ #category : 'parsing' }
JinjaDebugging >> parse: aParser [

	| node |
	node := JinjaDebugNode at: aParser advance.
	^ (JinjaOutputNode at: node) nodes: { node }
]

{ #category : 'accessing' }
JinjaDebugging >> tags [

	^ #( 'debug' )
]
