"
I am an undefined value that shows itself in the output.

```smalltalk
| environment |
environment := JinjaEnvironment new.
environment undefinedClass: JinjaDebugUndefined.
(environment templateFromString: 'Hello {{ name }}') render ""'Hello {{ name }}'""
```
"
Class {
	#name : 'JinjaDebugUndefined',
	#superclass : 'JinjaUndefined',
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'printing' }
JinjaDebugUndefined >> textIn: aRun [

	| message |
	message := hint ifNotNil: [ 'undefined value printed: ' , hint ] ifNil: [
			           object == JinjaMissing
				           ifTrue: [ aRun textOf: name ]
				           ifFalse: [
						           'no such element: {1}[{2}]' format: {
								           (object jinjaType describe: object).
								           (aRun printOf: name) } ] ].
	^ String streamContents: [ :stream | stream << '{{ ' << message << ' }}' ]
]

{ #category : 'accessing' }
JinjaDebugUndefined >> typeName [

	^ 'DebugUndefined'
]
