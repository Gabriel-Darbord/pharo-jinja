"
I am what `joiner("", "")` gives to a template: nothing when I am called for the first time, and the separator each time after that.

```smalltalk
(JinjaTemplate fromString: '{% set comma = joiner("", "") %}{% for i in range(3) %}{{ comma() }}{{ i }}{% endfor %}') render.
	""'0, 1, 2'""
```
"
Class {
	#name : 'JinjaJoiner',
	#superclass : 'JinjaObject',
	#instVars : [
		'separator',
		'isUsed'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaJoiner class >> with: aValue [

	^ self new setSeparator: aValue
]

{ #category : 'template' }
JinjaJoiner >> call: arguments keywords: keywords in: aFrame [

	(JinjaSignature from: #(  )) bind: arguments keywords: keywords for: 'joiner'.
	isUsed ifTrue: [ ^ separator ].
	isUsed := true.
	^ ''
]

{ #category : 'testing' }
JinjaJoiner >> isCallable [

	^ true
]

{ #category : 'testing' }
JinjaJoiner >> isUsed [

	<jinjaAttribute: 'used'>
	^ isUsed
]

{ #category : 'accessing' }
JinjaJoiner >> pythonModule [

	^ 'jinja2.utils.'
]

{ #category : 'accessing' }
JinjaJoiner >> pythonName [

	^ 'Joiner'
]

{ #category : 'accessing' }
JinjaJoiner >> separator [

	<jinjaAttribute: 'sep'>
	^ separator
]

{ #category : 'initialization' }
JinjaJoiner >> setSeparator: aValue [

	separator := aValue.
	isUsed := false
]
