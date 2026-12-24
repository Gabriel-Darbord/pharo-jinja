"
I say how much a rendering may use.

- `duration`: the time, 10 seconds.
- `maximumMemory`: how many bytes the memory of the image may grow meanwhile, 500 million.
- `maximumSize`: the characters of the output, and the characters or elements of any value, 10 million.
- `maximumRange`: the length of a `range`, 100000 as in the sandbox of Jinja.
- `maximumDepth`: how deep macros, includes, recursive loops and values may nest, 400.
- `maximumDigits`: the decimal digits of an integer, 100000. As in Python, one with more than 4300 is not printed.

```smalltalk
| environment |
environment := JinjaEnvironment new.
environment limits duration: 1 second.
environment limits maximumSize: 10000.
[ (environment templateFromString: '{{ ""x"" * 20000 }}') render ]
	on: JinjaLimitError
	do: [ :error | error description ]
	""'line 1: a value or the output has more than 10000 characters or elements'""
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
		'maximumDigits',
		'maximumMemory'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'accessing' }
JinjaLimits >> duration [

	^ duration
]

{ #category : 'accessing' }
JinjaLimits >> duration: anObject [

	duration := anObject
]

{ #category : 'converting' }
JinjaLimits >> forConstants [
	"Answer the limits for what is computed while a template is prepared, all constants together. What needs more is left for the rendering."

	^ self copy
		  duration: (duration min: 1 second);
		  maximumSize: (maximumSize min: 10000);
		  maximumDigits: (maximumDigits min: 1000);
		  yourself
]

{ #category : 'initialization' }
JinjaLimits >> initialize [

	super initialize.
	duration := 10 seconds.
	maximumMemory := 500000000.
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
JinjaLimits >> maximumMemory [

	^ maximumMemory
]

{ #category : 'accessing' }
JinjaLimits >> maximumMemory: anObject [

	maximumMemory := anObject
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
