"
I test objects of the program in a template.
"
Class {
	#name : 'JinjaObjectTest',
	#superclass : 'JinjaTestCase',
	#instVars : [
		'person'
	],
	#category : 'Jinja-Tests-Values',
	#package : 'Jinja-Tests',
	#tag : 'Values'
}

{ #category : 'asserting' }
JinjaObjectTest >> assert: aString renders: expected [

	self assert: aString with: { ('person' -> person) } renders: expected
]

{ #category : 'running' }
JinjaObjectTest >> setUp [

	super setUp.
	person := JinjaTestPerson named: 'Ada'.
	person friends: { (JinjaTestPerson named: 'Bob') }.
	environment policy allow: #( name friends greet: from:to: fail ) of: JinjaTestPerson
]

{ #category : 'tests' }
JinjaObjectTest >> testAttribute [

	self
		assertExpressions:
			#( 'person.name' 'Ada' 'person["name"]' 'Ada' 'person | attr("name")' 'Ada' 'person.name | upper' 'ADA' 'person.friends[0].name'
			   'Bob' 'person.name()' 'Ada' )
		with: { ('person' -> person) }
]

{ #category : 'tests' }
JinjaObjectTest >> testCollectionsOfPharo [

	self
		assertExpressions:
			#( 'array' '[1, 2]' 'ordered' '[1, 2]' 'interval' '[1, 2, 3]' 'symbol' 'text' 'character' 'a' 'set' '{1}' 'half' '0.5' 'date'
			   '2 January 2026' 'dictionary.a' '1' 'dictionary["a"]' '1' 'nothing' 'None' 'array[-1]' '2' )
		with: {
				('array' -> #( 1 2 )).
				('ordered' -> (OrderedCollection with: 1 with: 2)).
				('interval' -> (1 to: 3)).
				('symbol' -> #text).
				('character' -> $a).
				('set' -> (Set with: 1)).
				('half' -> (1 / 2)).
				('date' -> (Date year: 2026 month: 1 day: 2)).
				('dictionary' -> (Dictionary with: #a -> 1)).
				('nothing' -> nil) }
]

{ #category : 'tests' }
JinjaObjectTest >> testErrorOfTheObject [

	self
		should: [ self render: '{{ person.fail }}' with: { ('person' -> person) } ]
		raise: Error
		whoseDescriptionIncludes: 'the program failed'
		description: 'the error of the program'
]

{ #category : 'tests' }
JinjaObjectTest >> testInFilters [

	| data |
	data := { ('people' -> {
		         (JinjaTestPerson named: 'Eve').
		         person }) }.
	self assert: '{{ people | map(attribute="name") | join(", ") }}' with: data renders: 'Eve, Ada'.
	self assert: '{{ (people | sort(attribute="name") | first).name }}' with: data renders: 'Ada'.
	self assert: '{{ people | selectattr("name", "eq", "Eve") | list }}' with: data renders: '[person Eve]'
]

{ #category : 'tests' }
JinjaObjectTest >> testMethod [

	self assert: '{{ person.greet("Eve") }}' renders: 'Hello Eve, I am Ada'.
	self assert: '{{ person.from_to("Paris", "Rome") }}' renders: 'Ada goes from Paris to Rome'.
	self
		assert: '{{ person.greet() }}'
		with: { ('person' -> person) }
		fails: JinjaTypeError
		saying: '#greet: needs 1 arguments without names'
]

{ #category : 'tests' }
JinjaObjectTest >> testPolicyBelongsToOneEnvironment [

	| copy |
	copy := environment copy.
	copy policy allow: #( isDeleted ) of: JinjaTestPerson.
	self assert: ((copy templateFromString: '{{ person.isDeleted }}') render: { ('person' -> person) }) equals: 'False'.
	self assert: (self errorOf: '{{ person.isDeleted }}' with: { ('person' -> person) }) class equals: JinjaSecurityError
]

{ #category : 'tests' }
JinjaObjectTest >> testSubclassMayDoTheSame [

	environment policy allow: #( printString ) of: Object.
	self assert: '{{ person.printString }} {{ person.name }}' renders: 'person Ada Ada'
]

{ #category : 'tests' }
JinjaObjectTest >> testValue [

	self
		assertExpressions:
			#( 'person' 'person Ada' 'person == person' 'True' 'person in [person]' 'True' 'person is callable' 'False' 'person.greet is callable'
			   'True' 'person.other is defined' 'False' 'person and 1' '1' )
		with: { ('person' -> person) }
]
