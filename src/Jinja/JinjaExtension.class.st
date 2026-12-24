"
I add tags to the language. One of my subclasses says which ones in `tags`, and makes the nodes for them in `parse:`. An environment only knows the extensions that it has been given.

```smalltalk
| environment |
environment := JinjaEnvironment new addExtension: JinjaLoopControls new; yourself.
(environment templateFromString: '{% for i in range(9) %}{% if i == 3 %}{% break %}{% endif %}{{ i }}{% endfor %}') render
	""'012'""
```
"
Class {
	#name : 'JinjaExtension',
	#superclass : 'Object',
	#category : 'Jinja-Extensions',
	#package : 'Jinja',
	#tag : 'Extensions'
}

{ #category : 'accessing' }
JinjaExtension >> addTo: anEnvironment [
	"Give the environment the filters, tests and globals that my tags need."

	
]

{ #category : 'parsing' }
JinjaExtension >> parse: aParser [
	"Read a tag whose name is the current token, up to the end of its last mark. Answer one or more nodes."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JinjaExtension >> tags [
	"Answer the names of my tags."

	^ #(  )
]
