"
I am `float`.
"
Class {
	#name : 'JinjaFloatType',
	#superclass : 'JinjaNumberType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'printing' }
JinjaFloatType >> escapedTextOf: aValue in: aRun [

	^ JinjaFloats print: aValue
]

{ #category : 'methods' }
JinjaFloatType >> float: aValue fromHexadecimal: aString in: aRun [

	<jinjaMethod: 'fromhex' arguments: #( string )>
	JinjaUnsupportedError signal: 'float.fromhex'
]

{ #category : 'methods' }
JinjaFloatType >> hexadecimalOf: aValue in: aRun [

	<jinjaMethod: 'hex' arguments: #(  )>
	JinjaUnsupportedError signal: 'float.hex'
]

{ #category : 'methods' }
JinjaFloatType >> isWhole: aValue in: aRun [

	<jinjaMethod: 'is_integer' arguments: #(  )>
	^ (aValue isNaN or: [ aValue isInfinite ]) not and: [ aValue fractionPart = 0.0 ]
]

{ #category : 'accessing' }
JinjaFloatType >> name [

	^ 'float'
]

{ #category : 'printing' }
JinjaFloatType >> print: aValue on: aStream in: aRun [

	aStream nextPutAll: (JinjaFloats print: aValue)
]

{ #category : 'printing' }
JinjaFloatType >> textOf: aValue in: aRun [

	^ JinjaFloats print: aValue
]
