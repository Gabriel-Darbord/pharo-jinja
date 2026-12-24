"
I am an undefined value whose attributes and elements are undefined as well, instead of an error.

```smalltalk
| environment |
environment := JinjaEnvironment new.
environment undefinedClass: JinjaChainableUndefined.
(environment templateFromString: '[{{ a.b.c }}]') render ""'[]'""
```
"
Class {
	#name : 'JinjaChainableUndefined',
	#superclass : 'JinjaUndefined',
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'accessing' }
JinjaChainableUndefined >> attribute: aValue in: aRun [

	^ self
]

{ #category : 'testing' }
JinjaChainableUndefined >> isSafe [
	"The class of Python has the method `__html__`."

	^ true
]

{ #category : 'accessing' }
JinjaChainableUndefined >> typeName [

	^ 'ChainableUndefined'
]
