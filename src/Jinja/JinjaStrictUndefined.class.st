"
I am an undefined value that a template can only test with `is defined` or replace with `default`. All other uses are errors, also to write me or to compare me.

```smalltalk
| environment |
environment := JinjaEnvironment new.
environment undefinedClass: JinjaStrictUndefined.
(environment templateFromString: '{{ name | default(""nobody"") }}') render ""'nobody'""
```
"
Class {
	#name : 'JinjaStrictUndefined',
	#superclass : 'JinjaUndefined',
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'comparing' }
JinjaStrictUndefined >> asKey [

	self failIn: (JinjaRun in: JinjaEnvironment default)
]

{ #category : 'accessing' }
JinjaStrictUndefined >> elementsIn: aRun [

	self failIn: aRun
]

{ #category : 'comparing' }
JinjaStrictUndefined >> equals: aValue in: aRun [

	self failIn: aRun
]

{ #category : 'testing' }
JinjaStrictUndefined >> isTrueIn: aRun [

	self failIn: aRun
]

{ #category : 'printing' }
JinjaStrictUndefined >> textIn: aRun [

	self failIn: aRun
]

{ #category : 'accessing' }
JinjaStrictUndefined >> typeName [

	^ 'StrictUndefined'
]
