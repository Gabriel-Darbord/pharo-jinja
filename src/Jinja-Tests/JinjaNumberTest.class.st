"
I test how numbers are computed, read and written.
"
Class {
	#name : 'JinjaNumberTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Values',
	#package : 'Jinja-Tests',
	#tag : 'Values'
}

{ #category : 'tests' }
JinjaNumberTest >> testErrors [

	self assertExpressionsFail:
		#( #( '1 / 0' 'ZeroDivisionError' 'division by zero' ) #( '1 // 0' 'ZeroDivisionError' 'integer division or modulo by zero' )
		   #( '1.0 % 0' 'ZeroDivisionError' 'float modulo by zero' ) #( '"a" + 1' 'TypeError' 'can only concatenate str (not "int") to str' )
		   #( '1 + "a"' 'TypeError' 'unsupported operand type(s) for +: ''int'' and ''str''' )
		   #( '[1] + (2,)' 'TypeError' 'can only concatenate list (not "tuple") to list' )
		   #( '-"a"' 'TypeError' 'bad operand type for unary -: ''str''' )
		   #( '1 < "a"' 'TypeError' '''<'' not supported between instances of ''int'' and ''str''' )
		   #( '{} < {}' 'TypeError' '''<'' not supported between instances of ''dict'' and ''dict''' )
		   #( '0 ** -1' 'ZeroDivisionError' '0.0 cannot be raised to a negative power' ) )
]

{ #category : 'tests' }
JinjaNumberTest >> testFloatOperations [

	self assertExpressions: #( '7.0 // 2' '3.0' '-7.5 % 2' '0.5' '2.0 ** 3' '8.0' '1 == 1.0' 'True' '0.1 + 0.2 == 0.3'
	   'False' )
]

{ #category : 'tests' }
JinjaNumberTest >> testIntegers [

	self assertExpressions:
		#( '10 ** 20' '100000000000000000000' '0b11 + 0x1F' '34' '7 // -2' '-4' '7 % -3' '-2' '-7 // 2' '-4' 'true + true' '2' )
]

{ #category : 'tests' }
JinjaNumberTest >> testPrintFloat [

	self assertExpressions:
		#( '1.0' '1.0' '1e16' '1e+16' '1e15' '1000000000000000.0' '0.1 + 0.2' '0.30000000000000004' '1e-5' '1e-05' '0.0001' '0.0001'
		   '-0.0' '-0.0' '1e400' 'inf' '-1e400' '-inf' '1e400 - 1e400' 'nan' '2 ** 0.5' '1.4142135623730951' '1 / 3' '0.3333333333333333'
		   '123456789012345678.0' '1.2345678901234568e+17' )
]

{ #category : 'tests' }
JinjaNumberTest >> testPrintFloatBetweenTwoTexts [
	"The exact value of the first ones is in the middle of two texts: the even one is right, but not when it belongs to another float."

	self assertExpressions:
		#( '1000000000000000.0 / 1.3' '769230769230769.2' '549755813888.03125' '549755813888.0312' '2.0 ** -24' '5.960464477539063e-08' )
]

{ #category : 'tests' }
JinjaNumberTest >> testRound [

	self assertExpressions:
		#( '2.5 | round' '2.0' '2.675 | round(2)' '2.67' '1234 | round(-2)' '1200' '2.1 | round(0, "ceil")' '3.0' '2.9 | round(method="floor")'
		   '2.0' )
]
