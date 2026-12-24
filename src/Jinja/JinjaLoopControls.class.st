"
I add the tags `break` and `continue`, which leave a loop or go to its next element. Python calls me `jinja2.ext.loopcontrols`.

```smalltalk
(JinjaEnvironment new
	addExtension: JinjaLoopControls new;
	templateFromString: '{% for i in range(9) %}{% if i > 2 %}{% break %}{% endif %}{{ i }}{% endfor %}') render.
	""'012'""
```
"
Class {
	#name : 'JinjaLoopControls',
	#superclass : 'JinjaExtension',
	#category : 'Jinja-Extensions',
	#package : 'Jinja',
	#tag : 'Extensions'
}

{ #category : 'parsing' }
JinjaLoopControls >> parse: aParser [

	| token |
	token := aParser advance.
	^ (token value = 'break'
		   ifTrue: [ JinjaBreakNode ]
		   ifFalse: [ JinjaContinueNode ]) at: token
]

{ #category : 'accessing' }
JinjaLoopControls >> tags [

	^ #( 'break' 'continue' )
]
