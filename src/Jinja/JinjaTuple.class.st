"
I am a tuple of Python, such as `(1, 2)`. A plain Array is a list for a template.
"
Class {
	#name : 'JinjaTuple',
	#superclass : 'Array',
	#type : 'variable',
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'converting' }
JinjaTuple >> jinjaType [

	^ JinjaTupleType instance
]
