"
I am a tuple of Python, such as `(1, 2)`. A plain Array is a list for a template.

```smalltalk
(JinjaTemplate fromString: '{{ pair }} {{ pair[1] }}') render: { 'pair' -> (JinjaTuple withAll: #( 1 2 )) }.
	""'(1, 2) 2'""
```
"
Class {
	#name : 'JinjaTuple',
	#superclass : 'Array',
	#type : 'variable',
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'accessing' }
JinjaTuple >> jinjaType [

	^ JinjaTupleType instance
]
