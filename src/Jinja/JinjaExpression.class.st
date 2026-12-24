"
I am an expression that stands alone, without a template around it. I answer a value, not a text.

```smalltalk
| expression |
expression := JinjaEnvironment new expressionFromString: 'price * 2 > 10'.
expression valueWith: { 'price' -> 7 } asDictionary
	""true""
```
"
Class {
	#name : 'JinjaExpression',
	#superclass : 'Object',
	#instVars : [
		'template'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JinjaExpression class >> from: aString environment: anEnvironment [

	^ self new setTemplate: (JinjaExpressionTemplate from: aString name: nil environment: anEnvironment)
]

{ #category : 'accessing' }
JinjaExpression >> requirements [
	"Answer what I need to be computed: variables, filters, tests and functions."

	^ template requirements
]

{ #category : 'initialization' }
JinjaExpression >> setTemplate: aTemplate [

	template := aTemplate
]

{ #category : 'evaluating' }
JinjaExpression >> value [

	^ self valueWith: #(  )
]

{ #category : 'evaluating' }
JinjaExpression >> valueWith: aDictionary [
	"Answer the value as a template sees it, or nil when it is undefined."

	| value |
	value := (template module: aDictionary) at: 'result'.
	^ value jinjaType isUndefined ifFalse: [ value ]
]
