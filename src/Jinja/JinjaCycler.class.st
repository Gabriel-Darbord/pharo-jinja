"
I am what `cycler(""odd"", ""even"")` gives to a template: each `next()` is the next one of my items, and the first one follows the last one.

```smalltalk
(JinjaTemplate fromString: '{% set row = cycler(""odd"", ""even"") %}{% for i in range(3) %}{{ row.next() }} {% endfor %}') render.
	""'odd even odd '""
```
"
Class {
	#name : 'JinjaCycler',
	#superclass : 'JinjaObject',
	#instVars : [
		'items',
		'position'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaCycler class >> on: items [

	^ self new setItems: items
]

{ #category : 'accessing' }
JinjaCycler >> current [

	<jinjaAttribute: 'current'>
	^ (items at: position) asJinjaValue
]

{ #category : 'accessing' }
JinjaCycler >> next [

	<jinjaMethod: 'next' arguments: #(  )>
	| item |
	item := self current.
	position := position \\ items size + 1.
	^ item
]

{ #category : 'accessing' }
JinjaCycler >> pythonItems [

	<jinjaAttribute: 'items'>
	^ items
]

{ #category : 'accessing' }
JinjaCycler >> pythonModule [

	^ 'jinja2.utils.'
]

{ #category : 'accessing' }
JinjaCycler >> pythonName [

	^ 'Cycler'
]

{ #category : 'accessing' }
JinjaCycler >> pythonPosition [

	<jinjaAttribute: 'pos'>
	^ position - 1
]

{ #category : 'accessing' }
JinjaCycler >> reset [

	<jinjaMethod: 'reset' arguments: #(  )>
	position := 1.
	^ nil
]

{ #category : 'initialization' }
JinjaCycler >> setItems: aCollection [

	items := aCollection.
	self reset
]
