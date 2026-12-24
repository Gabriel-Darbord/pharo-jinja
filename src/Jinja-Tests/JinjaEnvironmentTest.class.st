"
I test the settings of an environment.
"
Class {
	#name : 'JinjaEnvironmentTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Templates',
	#package : 'Jinja-Tests',
	#tag : 'Templates'
}

{ #category : 'tests' }
JinjaEnvironmentTest >> testCopy [
	"A copy changes for itself."

	| copy |
	copy := environment copy.
	copy globalAt: 'x' put: 1.
	copy syntax variableStart: '<<'.
	copy limits maximumRange: 1.
	self assert: '{{ x }}{{ range(3) | sum }}' renders: '3'.
	self assert: (copy templateFromString: '<< x }}') render equals: '1'
]

{ #category : 'tests' }
JinjaEnvironmentTest >> testDataAsDictionaryOrAssociations [

	| template |
	template := environment templateFromString: '{{ x }}'.
	self assert: (template render: { ('x' -> 1) }) equals: '1'.
	self assert: (template render: { ('x' -> 1) } asDictionary) equals: '1'.
	self assert: (template render: { (#x -> 1) }) equals: '1'
]

{ #category : 'tests' }
JinjaEnvironmentTest >> testDelimiters [

	environment syntax
		blockStart: '<%';
		blockEnd: '%>';
		variableStart: '${';
		variableEnd: '}';
		commentStart: '<#';
		commentEnd: '#>'.
	self assert: '<% for i in [1, 2] %>${i}<# no #>,<% endfor %>{{ i }}' renders: '1,2,{{ i }}'
]

{ #category : 'tests' }
JinjaEnvironmentTest >> testExpression [

	| expression |
	expression := environment expressionFromString: 'price * 2 > limit'.
	self assert: (expression valueWith: {
				 ('price' -> 5).
				 ('limit' -> 9) }).
	self deny: (expression valueWith: {
				 ('price' -> 1).
				 ('limit' -> 9) }).
	self assert: (environment expressionFromString: '[1, 2][0]') value equals: 1.
	self assert: (environment expressionFromString: 'missing') value isNil
]

{ #category : 'tests' }
JinjaEnvironmentTest >> testFilterOfTheProgram [

	environment filterAt: 'shout' put: [ :text :mark | text asUppercase , mark ].
	self assert: '{{ "tea" | shout("!") }}' renders: 'TEA!'
]

{ #category : 'tests' }
JinjaEnvironmentTest >> testFinalize [

	environment finalizeBlock: [ :value | value ifNil: [ '' ] ].
	self assert: '{{ none }}|{{ 1 }}|{{ x }}' with: { ('x' -> nil) } renders: '|1|'
]

{ #category : 'tests' }
JinjaEnvironmentTest >> testFunctionWithContext [

	environment globalAt: 'greeting' put: (JinjaFunction withContext: [ :context :word | word , ' ' , (context at: 'name') ]).
	self assert: '{{ greeting("Hello") }}' with: { ('name' -> 'Ada') } renders: 'Hello Ada'
]

{ #category : 'tests' }
JinjaEnvironmentTest >> testFunctionWithKeywords [

	environment globalAt: 'count' put: (JinjaFunction withKeywords: [ :one :two :keywords | one + two + (keywords at: 'a') ]).
	self assert: '{{ count(1, 2, a=3) }}' renders: '6'.
	self assert: '{{ count(1, a=3) }}' fails: JinjaTypeError saying: 'function() takes 2 arguments but 1 were given'
]

{ #category : 'tests' }
JinjaEnvironmentTest >> testGlobal [

	environment globalAt: 'site' put: 'Pharo'.
	self assert: '{{ site }}' renders: 'Pharo'.
	self assert: '{{ site }}' with: { ('site' -> 'other') } renders: 'other'
]

{ #category : 'tests' }
JinjaEnvironmentTest >> testLineStatements [

	environment syntax
		lineStatementPrefix: '#';
		lineCommentPrefix: '##'.
	self assert: (String lf join: #( '# for i in [1, 2]' '{{ i }} ## no' '# endfor' )) renders: (String lf join: #( '1' '2' '' ))
]

{ #category : 'tests' }
JinjaEnvironmentTest >> testNewlines [

	environment syntax newlineSequence: String crlf.
	self
		assert: 'a
b'
		renders: 'a' , String crlf , 'b'.
	self
		assert: 'a
'
		renders: 'a'.
	environment syntax keepTrailingNewline: true.
	self
		assert: 'a
'
		renders: 'a' , String crlf
]

{ #category : 'tests' }
JinjaEnvironmentTest >> testRenderDoesNotChangeTheData [

	| data |
	data := { ('x' -> 1) } asDictionary.
	(environment templateFromString: '{% set x = 2 %}{% set y = 3 %}{{ x }}') render: data.
	self assert: data equals: { ('x' -> 1) } asDictionary
]

{ #category : 'tests' }
JinjaEnvironmentTest >> testTemplateInSeveralProcesses [
	"A template keeps nothing of a rendering, so that several processes can use it."

	| template results done |
	template := environment templateFromString:
		            '{% set n = namespace(v=0) %}{% for i in range(200) %}{% set n.v = n.v + x %}{% endfor %}{{ n.v }}'.
	results := Array new: 4.
	done := Semaphore new.
	1 to: 4 do: [ :each |
			[
				results at: each put: (template render: { ('x' -> each) }).
				done signal ] fork ].
	4 timesRepeat: [ done wait ].
	self assert: results equals: #( '200' '400' '600' '800' )
]

{ #category : 'tests' }
JinjaEnvironmentTest >> testTestOfTheProgram [

	environment testAt: 'big' put: [ :number | number > 10 ].
	self assert: '{{ 5 is big }} {{ 50 is big }} {{ 5 is not big }}' renders: 'False True True'
]
