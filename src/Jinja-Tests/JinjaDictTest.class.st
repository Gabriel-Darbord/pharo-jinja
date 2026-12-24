"
I test how a `JinjaDict` keeps its keys, also those that have the same hash in Pharo.
"
Class {
	#name : 'JinjaDictTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Values',
	#package : 'Jinja-Tests',
	#tag : 'Values'
}

{ #category : 'asserting' }
JinjaDictTest >> assertCollection: aCollection equals: anotherCollection [

	self assert: aCollection asArray equals: anotherCollection asArray
]

{ #category : 'asserting' }
JinjaDictTest >> assertKeepsAll: keys [
	"Put the keys, look for each one, and remove them in an order that leaves holes."

	| dictionary |
	dictionary := JinjaDict new.
	keys withIndexDo: [ :each :index | dictionary at: each put: index ].
	self assert: dictionary size equals: keys size.
	self assertCollection: dictionary keys equals: keys asArray.
	keys withIndexDo: [ :each :index | self assert: (dictionary at: each) equals: index ].
	keys withIndexDo: [ :each :index |
		index \\ 3 = 0 ifFalse: [ self assert: (dictionary removeKey: each ifAbsent: [ nil ]) equals: index ] ].
	keys withIndexDo: [ :each :index | self assert: (dictionary includesKey: each) equals: index \\ 3 = 0 ].
	self assert: dictionary size equals: keys size // 3.
	self assert: dictionary removeLast key equals: (keys at: keys size // 3 * 3).
	dictionary at: keys first put: 'again'.
	self assert: dictionary keys last equals: keys first
]

{ #category : 'accessing' }
JinjaDictTest >> keysWithOneHash: aSize [
	"Answer texts that have the same hash in Pharo: they are made of two parts that have."

	^ (1 to: aSize) collect: [ :each |
			  '' join: ((1 to: 16) collect: [ :bit |
						   (each bitAt: bit) = 0
							   ifTrue: [ 'njkjojve' ]
							   ifFalse: [ 'unufzzbm' ] ]) ]
]

{ #category : 'tests' }
JinjaDictTest >> testDisjointSetsStopAtTheFirstCommonElement [
	"What comes after it is not looked at, so a list there is no error."

	self
		assertExpressions: #( 'letters.isdisjoint(["a", [1]])' 'False' 'letters.isdisjoint(["b", 1])' 'True' )
		with: { ('letters' -> (Set with: 'a')) }.
	self
		should: [ self render: '{{ letters.isdisjoint(["b", [1]]) }}' with: { ('letters' -> (Set with: 'a')) } ]
		raise: JinjaTypeError
]

{ #category : 'tests' }
JinjaDictTest >> testEqualKeysOfOtherTypes [
	"This is so in a crowded table as well."

	| dictionary size |
	dictionary := JinjaDict new.
	size := 2 raisedTo: 28.
	0 to: 50 do: [ :each |
			dictionary at: each * size + 1 put: 'integer'.
			dictionary at: (JinjaTuple with: each * size + 1) put: 'tuple' ].
	self assert: dictionary size equals: 102.
	0 to: 50 do: [ :each |
			self assert: (dictionary at: (each * size + 1) asFloat) equals: 'integer'.
			self assert: (dictionary at: (JinjaTuple with: (each * size + 1) asFloat)) equals: 'tuple' ].
	self assert: (dictionary at: true) equals: 'integer'
]

{ #category : 'tests' }
JinjaDictTest >> testHashOfCrowdedTable [

	| table |
	table := JinjaCrowdedKeyTable new.
	{
		(1 -> 1.0).
		(0 -> 0.0 negated).
		((2 raisedTo: 100) -> (2 raisedTo: 100) asFloat).
		(1 / 2 -> 0.5).
		(#name -> 'name').
		('name' asWideString -> 'name').
		(#( 1 #( 2 'a' ) ) -> #( 1.0 #( 2.0 #a ) )) } do: [ :each |
		self assert: (table hashOf: each key) equals: (table hashOf: each value) ].
	self
		assert:
		(#( 1 -1 256 '1' 0.1 -0.1 #( 1 ) #( #( 1 ) ) #( 1 1 ) #(  ) '' nil ) collect: [ :each | table hashOf: each ] as: Set) size
		equals: 12
]

{ #category : 'tests' }
JinjaDictTest >> testKeys [

	self assertKeepsAll: (1 to: 100).
	self assertKeepsAll: ((1 to: 100) collect: [ :each | each printString ]).
	self assertKeepsAll: ((1 to: 100) collect: [ :each | JinjaTuple with: each with: 'a' ])
]

{ #category : 'tests' }
JinjaDictTest >> testKeysWithOneHash [

	| texts |
	texts := self keysWithOneHash: 100.
	self assert: (texts collect: [ :each | each hash ] as: Set) size equals: 1.
	self assertKeepsAll: texts.
	self assertKeepsAll: (texts collect: [ :each | JinjaTuple with: each with: 1 ]).
	self assertKeepsAll: ((1 to: 100) collect: [ :each | each * (2 raisedTo: 28) ]).
	self assertKeepsAll: ((1 to: 100) collect: [ :each | (2 raisedTo: 100) + (each * (2 raisedTo: 28)) ])
]

{ #category : 'tests' }
JinjaDictTest >> testNotANumber [
	"Python looks first whether the key is the same object."

	self
		assertExpressions: #( '{n: 1}[n]' '1' '{n: 1}.get("nan" | float)' 'None' '{(n, 1): 2}[(n, 1)]' '2' '[n, n, 1] | unique | list'
			   '[nan, 1]' )
		with: { ('n' -> Float nan) }
]

{ #category : 'tests' }
JinjaDictTest >> testSetsKeepTheOrder [

	self
		assertExpressions: #( 'letters.union(["c", "b", 1, true])' '{''a'', ''c'', ''b'', 1}' 'letters.union("cb").difference("a")'
			   '{''c'', ''b''}' 'letters.union("cb").intersection(["b", "a"])' '{''a'', ''b''}' 'letters.symmetric_difference("ab")'
			   '{''b''}' '"c" in letters.union("cb")' 'True' 'letters.union("cb") | length' '3' 'letters.union("") == letters'
			   'True' 'letters.difference("a")' 'set()' )
		with: { ('letters' -> (Set with: 'a')) }
]
