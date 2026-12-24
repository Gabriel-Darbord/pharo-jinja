"
I compute with numbers as Python does: `7 / 2` is `3.5`, `7 // 2` is `3`, and `True + 1` is `2`.
"
Class {
	#name : 'JinjaNumberType',
	#superclass : 'JinjaType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'operators' }
JinjaNumberType >> add: aValue with: anotherValue in: aRun [

	^ self
		  with: aValue
		  and: anotherValue
		  integers: [ :left :right | aRun checkInteger: left + right ]
		  floats: [ :left :right | left + right ]
]

{ #category : 'testing' }
JinjaNumberType >> canFold [

	^ true
]

{ #category : 'methods' }
JinjaNumberType >> conjugateOf: aValue in: aRun [

	<jinjaMethod: 'conjugate' arguments: #(  )>
	^ self numberFrom: aValue
]

{ #category : 'operators' }
JinjaNumberType >> divide: aValue with: anotherValue in: aRun [

	^ self
		  with: aValue
		  and: anotherValue
		  integers: [ :left :right | JinjaFloats divide: left by: right ]
		  floats: [ :left :right |
				  right = 0.0 ifTrue: [ JinjaZeroDivisionError signal: 'float division by zero' ].
				  left / right ]
]

{ #category : 'comparing' }
JinjaNumberType >> does: aValue equal: anotherValue in: aRun [

	| type |
	type := anotherValue jinjaType.
	^ type isNumeric and: [ (self numberFrom: aValue) = (type numberFrom: anotherValue) ]
]

{ #category : 'converting' }
JinjaNumberType >> floatFrom: aValue in: aRun [

	^ JinjaFloats from: (self numberFrom: aValue)
]

{ #category : 'operators' }
JinjaNumberType >> floorDivide: aValue with: anotherValue in: aRun [

	^ self
		  with: aValue
		  and: anotherValue
		  integers: [ :left :right |
				  right = 0 ifTrue: [ JinjaZeroDivisionError signal: 'integer division or modulo by zero' ].
				  left // right ]
		  floats: [ :left :right | JinjaFloats floorDivide: left by: right ]
]

{ #category : 'attributes' }
JinjaNumberType >> imaginaryOf: aValue [

	<jinjaAttribute: 'imag'>
	^ (self numberFrom: aValue) isInteger
		  ifTrue: [ 0 ]
		  ifFalse: [ 0.0 ]
]

{ #category : 'converting' }
JinjaNumberType >> integerFrom: aValue in: aRun [

	^ JinjaFloats truncate: (self numberFrom: aValue)
]

{ #category : 'comparing' }
JinjaNumberType >> is: aValue atMost: anotherValue in: aRun [

	| type |
	type := anotherValue jinjaType.
	^ type isNumeric
		  ifTrue: [ (self numberFrom: aValue) <= (type numberFrom: anotherValue) ]
		  ifFalse: [ JinjaMissing ]
]

{ #category : 'comparing' }
JinjaNumberType >> is: aValue lessThan: anotherValue in: aRun [

	| type |
	type := anotherValue jinjaType.
	^ type isNumeric
		  ifTrue: [ (self numberFrom: aValue) < (type numberFrom: anotherValue) ]
		  ifFalse: [ JinjaMissing ]
]

{ #category : 'testing' }
JinjaNumberType >> isNumeric [

	^ true
]

{ #category : 'testing' }
JinjaNumberType >> isTrue: aValue in: aRun [

	^ aValue ~= 0
]

{ #category : 'accessing' }
JinjaNumberType >> keyOf: aValue [

	^ self numberFrom: aValue
]

{ #category : 'operators' }
JinjaNumberType >> modulo: aValue with: anotherValue in: aRun [

	^ self
		  with: aValue
		  and: anotherValue
		  integers: [ :left :right |
				  right = 0 ifTrue: [ JinjaZeroDivisionError signal: 'integer modulo by zero' ].
				  left \\ right ]
		  floats: [ :left :right | JinjaFloats modulo: left by: right ]
]

{ #category : 'operators' }
JinjaNumberType >> multiply: aValue with: anotherValue in: aRun [

	^ self
		  with: aValue
		  and: anotherValue
		  integers: [ :left :right | aRun checkInteger: left * right ]
		  floats: [ :left :right | left * right ]
]

{ #category : 'operators' }
JinjaNumberType >> negate: aValue in: aRun [

	^ (self numberFrom: aValue) negated
]

{ #category : 'accessing' }
JinjaNumberType >> numberFrom: aValue [

	^ aValue
]

{ #category : 'operators' }
JinjaNumberType >> plus: aValue in: aRun [

	^ self numberFrom: aValue
]

{ #category : 'operators' }
JinjaNumberType >> power: aValue with: anotherValue in: aRun [

	^ self
		  with: aValue
		  and: anotherValue
		  integers: [ :left :right |
				  right < 0
					  ifTrue: [ JinjaFloats power: (JinjaFloats from: left) by: (JinjaFloats from: right) ]
					  ifFalse: [
							  left abs > 1 ifTrue: [ aRun checkBits: left highBitOfMagnitude * right ].
							  left raisedTo: right ] ]
		  floats: [ :left :right | JinjaFloats power: left by: right ]
]

{ #category : 'methods' }
JinjaNumberType >> ratioOf: aValue in: aRun [

	<jinjaMethod: 'as_integer_ratio' arguments: #(  )>
	| exact |
	exact := JinjaFloats exact: (JinjaFloats finite: (self numberFrom: aValue)).
	^ JinjaTuple with: exact numerator with: exact denominator
]

{ #category : 'attributes' }
JinjaNumberType >> realOf: aValue [

	<jinjaAttribute: 'real'>
	^ self numberFrom: aValue
]

{ #category : 'operators' }
JinjaNumberType >> subtract: aValue with: anotherValue in: aRun [

	^ self
		  with: aValue
		  and: anotherValue
		  integers: [ :left :right | aRun checkInteger: left - right ]
		  floats: [ :left :right | left - right ]
]

{ #category : 'private' }
JinjaNumberType >> with: aValue and: anotherValue integers: integerBlock floats: floatBlock [
	"Compute with integers when both are, and with floats when one is."

	| left right |
	anotherValue jinjaType isNumeric ifFalse: [ ^ JinjaMissing ].
	left := self numberFrom: aValue.
	right := anotherValue jinjaType numberFrom: anotherValue.
	^ (left isInteger and: [ right isInteger ])
		  ifTrue: [ integerBlock value: left value: right ]
		  ifFalse: [ floatBlock value: (JinjaFloats from: left) value: (JinjaFloats from: right) ]
]
