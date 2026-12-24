"
I am `int`.
"
Class {
	#name : 'JinjaIntegerType',
	#superclass : 'JinjaNumberType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'methods' }
JinjaIntegerType >> bitCountOf: aValue in: aRun [

	<jinjaMethod: 'bit_count' arguments: #(  )>
	^ ((self numberFrom: aValue) abs printStringBase: 2) occurrencesOf: $1
]

{ #category : 'methods' }
JinjaIntegerType >> bitLengthOf: aValue in: aRun [

	<jinjaMethod: 'bit_length' arguments: #(  )>
	^ (self numberFrom: aValue) highBitOfMagnitude
]

{ #category : 'methods' }
JinjaIntegerType >> bytesOf: aValue with: arguments with: keywords in: aRun [

	<jinjaMethod: 'to_bytes' arguments: #( '*args' '**kwargs' )>
	JinjaUnsupportedError signal: 'int.to_bytes: there are no bytes'
]

{ #category : 'attributes' }
JinjaIntegerType >> denominatorOf: aValue [

	<jinjaAttribute: 'denominator'>
	^ 1
]

{ #category : 'printing' }
JinjaIntegerType >> escapedTextOf: aValue in: aRun [

	^ self textOf: aValue in: aRun
]

{ #category : 'methods' }
JinjaIntegerType >> integer: aValue fromBytes: arguments with: keywords in: aRun [

	<jinjaMethod: 'from_bytes' arguments: #( '*args' '**kwargs' )>
	JinjaUnsupportedError signal: 'int.from_bytes: there are no bytes'
]

{ #category : 'testing' }
JinjaIntegerType >> isIntegral [

	^ true
]

{ #category : 'methods' }
JinjaIntegerType >> isWhole: aValue in: aRun [

	<jinjaMethod: 'is_integer' arguments: #(  )>
	^ true
]

{ #category : 'accessing' }
JinjaIntegerType >> name [

	^ 'int'
]

{ #category : 'attributes' }
JinjaIntegerType >> numeratorOf: aValue [

	<jinjaAttribute: 'numerator'>
	^ self numberFrom: aValue
]

{ #category : 'printing' }
JinjaIntegerType >> print: aValue on: aStream in: aRun [

	aStream nextPutAll: (self textOf: aValue in: aRun)
]

{ #category : 'printing' }
JinjaIntegerType >> textOf: aValue in: aRun [
	"Python refuses to print more than 4300 digits."

	| text |
	aValue class == SmallInteger ifTrue: [ ^ aValue printString ].
	text := aValue highBitOfMagnitude > 14286
		        ifTrue: [ '' ]
		        ifFalse: [ aValue printString ].
	(text isEmpty or: [ aValue abs >= (10 raisedTo: 4300) ]) ifTrue: [
		JinjaValueError signal: 'Exceeds the limit (4300 digits) for integer string conversion' ].
	^ text
]
