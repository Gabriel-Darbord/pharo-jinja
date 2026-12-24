"
I add the tag `debug`, which writes the variables, the filters and the tests that a template can use. Python calls me `jinja2.ext.debug`.

	((JinjaEnvironment new
		addExtension: JinjaDebugging new;
		templateFromString: '{% debug %}') render: { 'user' -> 'Ada' })
		includesSubstring: '''user'': ''Ada'''.
		""true""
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
