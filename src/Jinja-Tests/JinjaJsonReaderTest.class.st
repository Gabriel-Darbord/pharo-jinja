"
I test the reading of JSON.
"
Class {
	#name : 'JinjaJsonReaderTest',
	#superclass : 'TestCase',
	#category : 'Jinja-Tests-Chat',
	#package : 'Jinja-Tests',
	#tag : 'Chat'
}

{ #category : 'tests' }
JinjaJsonReaderTest >> testNumbers [

	| numbers |
	numbers := JinjaJsonReader read: '[0, -12, 1.0, 2e3, 1.5E-2, 123456789012345678901234567890]'.
	self assert: numbers equals: #( 0 -12 1.0 2000.0 0.015 123456789012345678901234567890 ).
	self assert: numbers third isFloat.
	self assert: numbers fourth isFloat
]

{ #category : 'tests' }
JinjaJsonReaderTest >> testOrder [

	self assert: (JinjaJsonReader read: '{"z": 1, "a": 2, "m": 3}') keys asArray equals: #( 'z' 'a' 'm' )
]

{ #category : 'tests' }
JinjaJsonReaderTest >> testStrings [

	self assert: (JinjaJsonReader read: '"a\"\\\/\n\t\u0041"') equals: (String streamContents: [ :stream |
				 stream
					 << 'a"\/';
					 lf;
					 tab;
					 << 'A' ]).
	self assert: (JinjaJsonReader read: '"\ud83d\ude00"') first asInteger equals: 16r1F600.
	self assert: ((JinjaJsonReader read: '"\ud83d\u0041"') collect: [ :each | each asInteger ] as: Array) equals: #( 16rD83D 16r41 )
]

{ #category : 'tests' }
JinjaJsonReaderTest >> testValues [

	self assert: (JinjaJsonReader read: ' [ true , false, null, [], {} ] ') equals: {
			true.
			false.
			nil.
			#(  ).
			OrderedDictionary new }
]

{ #category : 'tests' }
JinjaJsonReaderTest >> testWrong [

	#( '' '[' '[1' '[1,]' '{"a" 1}' '{a: 1}' '{"a": 1,}' '01' '1.' '-' '"' '"\x"' '"\u12"' 'nul' '1 2' ) do: [ :each |
		self should: [ JinjaJsonReader read: each ] raise: JinjaValueError ]
]
