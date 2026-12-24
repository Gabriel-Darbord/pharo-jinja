"
I test the operator % and the method format.
"
Class {
	#name : 'JinjaFormattingTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Values',
	#package : 'Jinja-Tests',
	#tag : 'Values'
}

{ #category : 'tests' }
JinjaFormattingTest >> testBraces [

	self assertExpressions:
		#( '"{0}-{1!r}-{k:>5}".format(1, "a", k="z")' '1-''a''-    z' '"{} {}".format(1, 2)' '1 2' '"{a[0]} {b[k]}".format(a=[1], b={"k": 2})'
		   '1 2' '"{{}}".format()' '{}' '"{:>{width}}".format("a", width=4)' '   a' '"{:,.2f}".format(1234567.891)'
		   '1,234,567.89' '"{:08.3f}".format(-3.14159)' '-003.142' '"{:^9}|".format("mid")' '   mid   |' '"{:*<5}".format("a")'
		   'a****' '"{:+d}".format(5)' '+5' '"{:%}".format(0.25)' '25.000000%' '"{:#x}".format(255)' '0xff' '"{:_}".format(1000000)'
		   '1_000_000' '"{:.3}".format("abcdef")' 'abc' '"{:g}".format(0.00001)' '1e-05' )
]

{ #category : 'tests' }
JinjaFormattingTest >> testBracesErrors [

	self assertExpressionsFail:
		#( #( '"{} {}".format(1)' 'IndexError' 'Replacement index 1 out of range for positional args tuple' )
		   #( '"{:d}".format("a")' 'ValueError' 'Unknown format code ''d'' for object of type ''str''' )
		   #( '"{:,}".format("a")' 'ValueError' 'Cannot specify '','' with ''s''.' )
		   #( '"{".format(1)' 'ValueError' 'Single ''{'' encountered in format string' )
		   #( '"{a}".format(b=1)' 'KeyError' '''a''' ) #( '"{} {0}".format(1)' 'ValueError' 'cannot switch from automatic field numbering to manual field specification' ) )
]

{ #category : 'tests' }
JinjaFormattingTest >> testPercent [

	self assertExpressions:
		#( '"%5.2f|%-5s|%05d|%x|%r" % (3.14159, "ab", 42, 255, "q")' ' 3.14|ab   |00042|ff|''q''' '"%(a)s and %(b)03d" % {"a": 1, "b": 7}'
		   '1 and 007' '"%c%%" % 65' 'A%' '"%e" % 1' '1.000000e+00' '"%g" % 1e20' '1e+20' '"%s" % none' 'None' '"%+d % d" % (5, 5)'
		   '+5  5' '"%.3s" % "abcdef"' 'abc' '"%*d" % (5, 42)' '   42' '"%#o" % 8' '0o10' )
]

{ #category : 'tests' }
JinjaFormattingTest >> testPercentErrors [

	self assertExpressionsFail: #( #( '"%d" % "a"' 'TypeError' '%d format: a real number is required, not str' )
		   #( '"%s" % (1, 2)' 'TypeError' 'not all arguments converted during string formatting' )
		   #( '"%s %s" % 1' 'TypeError' 'not enough arguments for format string' )
		   #( '"%q" % 1' 'ValueError' 'unsupported format character ''q'' (0x71) at index 1' )
		   #( '"%(a)s" % 1' 'TypeError' 'format requires a mapping' ) )
]
