"
I say how much a rendering may use.

- `duration`: the time, 10 seconds.
- `maximumSize`: the characters of the output, and the characters or elements of any value, 10 million.
- `maximumRange`: the length of a `range`, 100000 as in the sandbox of Jinja.
- `maximumDepth`: how deep macros, includes, recursive loops and values may nest, 400.
- `maximumDigits`: the decimal digits of an integer, 4300 as in Python when it prints one.

```smalltalk
| environment |
environment := JinjaEnvironment new.
environment limits duration: 1 second.
environment limits maximumSize: 10000.
(environment templateFromString: '{{ ""x"" * 20000 }}') render ""signals a JinjaLimitError""
```
"
Class {
	#name : 'JinjaLimits',
	#superclass : 'Object',
	#instVars : [
		'duration',
		'maximumSize',
		'maximumRange',
		'maximumDepth',
		'maximumDigits'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JinjaLimits class >> forConstants [
	"Answer the limits for what is computed while a template is prepared. What needs more is left for the rendering."

	^ self new
		  duration: 1 second;
		  maximumSize: 10000;
		  maximumDigits: 1000;
		  yourself
]

{ #category : 'accessing' }
JinjaLimits >> duration [

	^ duration
]

{ #category : 'accessing' }
JinjaLimits >> duration: anObject [

	duration := anObject
]

{ #category : 'initialization' }
JinjaLimits >> initialize [

	super initialize.
	duration := 10 seconds.
	maximumSize := 10000000.
	maximumRange := 100000.
	maximumDepth := 400.
	maximumDigits := 100000
]

{ #category : 'accessing' }
JinjaLimits >> maximumDepth [

	^ maximumDepth
]

{ #category : 'accessing' }
JinjaLimits >> maximumDepth: anObject [

	maximumDepth := anObject
]

{ #category : 'accessing' }
JinjaLimits >> maximumDigits [

	^ maximumDigits
]

{ #category : 'accessing' }
JinjaLimits >> maximumDigits: anObject [

	maximumDigits := anObject
]

{ #category : 'accessing' }
JinjaLimits >> maximumRange [

	^ maximumRange
]

{ #category : 'accessing' }
JinjaLimits >> maximumRange: anObject [

	maximumRange := anObject
]

{ #category : 'accessing' }
JinjaLimits >> maximumSize [

	^ maximumSize
]

{ #category : 'accessing' }
JinjaLimits >> maximumSize: anObject [

	maximumSize := anObject
]
