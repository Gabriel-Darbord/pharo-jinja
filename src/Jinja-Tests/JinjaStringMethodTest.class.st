"
I test the methods of Python strings.
"
Class {
	#name : 'JinjaStringMethodTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Values',
	#package : 'Jinja-Tests',
	#tag : 'Values'
}

{ #category : 'tests' }
JinjaStringMethodTest >> testArgumentsThatAreNoStrings [

	self assertExpressionsFail: #( #( '"a".find(1)' 'TypeError' 'find() argument 1 must be str, not int' )
		   #( '"a".rindex(1)' 'TypeError' 'rindex() argument 1 must be str, not int' )
		   #( '"a".replace("a", 1)' 'TypeError' 'replace() argument 2 must be str, not int' )
		   #( '"a".removeprefix(1)' 'TypeError' 'removeprefix() argument must be str, not int' )
		   #( '"a".lstrip(1)' 'TypeError' 'lstrip arg must be None or str' )
		   #( '"a".split(1)' 'TypeError' 'must be str or None, not int' ) #( '"a".partition(none)' 'TypeError' 'must be str, not NoneType' )
		   #( '"a".join(1)' 'TypeError' 'can only join an iterable' ) #( '"a".center(5, 1)' 'TypeError' 'The fill character must be a unicode character, not int' ) )
]

{ #category : 'tests' }
JinjaStringMethodTest >> testCase [

	self assertExpressions:
		#( '"hello world".title()' 'Hello World' '"Hello".swapcase()' 'hELLO' '"hello World".capitalize()' 'Hello world' '"abc".upper()'
		   'ABC' '"ABC".lower()' 'abc' '"stra\u00dfe".upper()' 'STRASSE' '"stra\u00dfe".casefold()' 'strasse' )
]

{ #category : 'tests' }
JinjaStringMethodTest >> testFill [

	self assertExpressions:
		#( '"abc".center(7, "*")' '**abc**' '"abc".ljust(5) ~ "|"' 'abc  |' '"abc".rjust(5)' '  abc' '"7".zfill(3)' '007' '"-7".zfill(4)'
		   '-007' '"a\tb".expandtabs(4)' 'a   b' ).
	self assertExpressionsFail: #( #( '"a".center(3, "ab")' 'TypeError' 'The fill character must be exactly one character long' ) )
]

{ #category : 'tests' }
JinjaStringMethodTest >> testFind [

	self assertExpressions:
		#( '"abc".find("c")' '2' '"abc".find("z")' '-1' '"abc".index("b")' '1' '"abcabc".rfind("a")' '3' '"abcabc".count("bc")'
		   '2' '"abc".startswith(("x", "a"))' 'True' '"abc".endswith("bc")' 'True' '"abc".startswith("b", 1)' 'True' ).
	self assertExpressionsFail: #( #( '"abc".index("z")' 'ValueError' 'substring not found' ) )
]

{ #category : 'tests' }
JinjaStringMethodTest >> testMissingMethodIsUndefined [

	self assertExpressions: #( '"abc".nope is defined' 'False' ).
	self assertExpressionsFail: #( #( '"abc".nope()' 'UndefinedError' '''str object'' has no attribute ''nope''' ) )
]

{ #category : 'tests' }
JinjaStringMethodTest >> testQuestions [

	self assertExpressions:
		#( '"abc".isalpha()' 'True' '"12".isdigit()' 'True' '"Ab".islower()' 'False' '"AB".isupper()' 'True' '"a1".isalnum()'
		   'True' '" ".isspace()' 'True' '"".isalpha()' 'False' '"Ab Cd".istitle()' 'True' '"a_1".isidentifier()' 'True' )
]

{ #category : 'tests' }
JinjaStringMethodTest >> testReplaceAndJoin [

	self assertExpressions: #( '"abc".replace("b", "--")' 'a--c' '"aaa".replace("a", "b", 2)' 'bba' '"-".join(["a", "b"])'
	   'a-b' ).
	self assertExpressionsFail: #( #( '"a".join([1])' 'TypeError' 'sequence item 0: expected str instance, int found' ) )
]

{ #category : 'tests' }
JinjaStringMethodTest >> testSeparatorStaysSafe [

	self assertExpressions:
		#( '"a<b".partition("<" | safe)' '(''a'', Markup(''<''), ''b'')' '"a<b".rpartition("<" | safe)' '(''a'', Markup(''<''), ''b'')' )
]

{ #category : 'tests' }
JinjaStringMethodTest >> testSplit [

	self assertExpressions:
		#( '"a,b,,c".split(",")' '[''a'', ''b'', '''', ''c'']' '" a  b ".split()' '[''a'', ''b'']' '"a b c".split(none, 1)'
		   '[''a'', ''b c'']' '"a-b-c".rsplit("-", 1)' '[''a-b'', ''c'']' '"a=b=c".partition("=")' '(''a'', ''='', ''b=c'')'
		   '"a=b=c".rpartition("=")' '(''a=b'', ''='', ''c'')' '"a\nb\r\nc".splitlines()' '[''a'', ''b'', ''c'']'
		   '"a\nb".splitlines(true)' '[''a\n'', ''b'']' ).
	self assertExpressionsFail: #( #( '"a".split("")' 'ValueError' 'empty separator' ) )
]

{ #category : 'tests' }
JinjaStringMethodTest >> testStartOfSeveral [
	"The elements after the one that fits are not looked at."

	self assertExpressions:
		#( '"abc".startswith(("a", 1))' 'True' '"abc".endswith(("x", "bc"))' 'True' '"abc".startswith(())' 'False' ).
	self assertExpressionsFail:
		#( #( '"abc".startswith((1, "a"))' 'TypeError' 'tuple for startswith must only contain str, not int' )
		   #( '"abc".endswith(("x", [1]))' 'TypeError' 'tuple for endswith must only contain str, not list' ) )
]

{ #category : 'tests' }
JinjaStringMethodTest >> testStrip [

	self assertExpressions:
		#( '"xxabcxx".strip("x")' 'abc' '"  a ".lstrip()' 'a ' '"  a ".rstrip()' '  a' '"unhappy".removeprefix("un")'
		   'happy' '"file.txt".removesuffix(".txt")' 'file' )
]

{ #category : 'tests' }
JinjaStringMethodTest >> testTranslate [

	self assertExpressions:
		#( '"abc".translate({97: "xy", 98: none, 99: 100})' 'xyd' '"abc".translate("abc".maketrans("ab", "ba", "c"))'
		   'ba' '"".translate(5)' '' '"".maketrans({"a": 5})' '{97: 5}' ).
	self assertExpressionsFail: #( #( '"a".translate(5)' 'TypeError' '''int'' object is not subscriptable' )
		   #( '"".maketrans("a", "")' 'ValueError' 'the first two maketrans arguments must have equal length' )
		   #( '"".split("", "a")' 'TypeError' '''str'' object cannot be interpreted as an integer' ) )
]
