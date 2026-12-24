"
I test that a template can not do what nobody allowed. The known ways out of the sandbox of Jinja have the number of their advisory.
"
Class {
	#name : 'JinjaSandboxTest',
	#superclass : 'JinjaTestCase',
	#instVars : [
		'person'
	],
	#category : 'Jinja-Tests-Environment',
	#package : 'Jinja-Tests',
	#tag : 'Environment'
}

{ #category : 'asserting' }
JinjaSandboxTest >> assertEmpty: expressions with: data [
	"What Python has, and a template may not have, is an undefined value: it is written as nothing, and more can not be done with it."

	expressions do: [ :each |
			self assert: '{{ ' , each , ' }}' with: data renders: ''.
			self assert: each -> (self errorOf: '{{ (' , each , ').x }}' with: data) class equals: each -> JinjaSecurityError ]
]

{ #category : 'asserting' }
JinjaSandboxTest >> denyExpressions: expressions with: data [
	"Each expression ends in an error of the sandbox, and nothing has happened."

	expressions do: [ :each |
			| error |
			error := self errorOf: '{{ ' , each , ' }}' with: data.
			self assert: each -> error class equals: each -> JinjaSecurityError.
			self deny: person isDeleted ]
]

{ #category : 'running' }
JinjaSandboxTest >> setUp [

	super setUp.
	person := JinjaTestPerson named: 'Ada'.
	person friends: { (JinjaTestPerson named: 'Bob') }.
	environment policy allow: #( name friends greet: ) of: JinjaTestPerson
]

{ #category : 'tests - Python' }
JinjaSandboxTest >> testAttributeNamesOfHtml [
	"CVE-2024-22195 and CVE-2024-34064"

	#( 'a b' 'a/b' 'a>b' 'a=b' ) , {
		('a' , String tab , 'b').
		('a' , String lf , 'b') } do: [ :each |
			| error |
			error := self errorOf: '{{ {name: 1} | xmlattr }}' with: { ('name' -> each) }.
			self assert: error class equals: JinjaValueError.
			self assert: error messageText equals: 'Invalid character in attribute name: ' , (JinjaText quote: each) ]
]

{ #category : 'tests - Pharo' }
JinjaSandboxTest >> testBlock [
	"A block among the data can not be evaluated."

	| data |
	data := {
		        ('block' -> [ person delete ]).
		        ('one' -> [ :each | person delete ]) }.
	self denyExpressions: #( 'block.value()' 'block.value' 'one.value(1)' 'block.fork()' ) with: data.
	#( 'block()' 'one(1)' ) do: [ :each | self assert: (self errorOf: '{{ ' , each , ' }}' with: data) class equals: JinjaTypeError ].
	self assert: (self errorOf: '{{ [1] | map(one) | list }}' with: data) class equals: JinjaRuntimeError.
	self deny: person isDeleted
]

{ #category : 'tests - Pharo' }
JinjaSandboxTest >> testDataStayAsTheyAre [
	"A template can not change the collections of the program, only those that it made itself."

	| list dictionary |
	list := OrderedCollection with: 1.
	dictionary := Dictionary with: 'a' -> 1.
	self
		denyExpressions:
			#( 'list.append(2)' 'list.clear()' 'list.pop()' 'list.insert(0, 1)' 'dictionary.update({"b": 1})' 'dictionary.pop("a")'
			   'dictionary.clear()' 'dictionary.setdefault("b", 1)' )
		with: {
				('list' -> list).
				('dictionary' -> dictionary) }.
	self assert: list asArray equals: #( 1 ).
	self assert: dictionary equals: (Dictionary with: 'a' -> 1).
	self assert: '{% set own = [1] %}{% set _ = own.append(2) %}{{ own }}' renders: '[1, 2]'
]

{ #category : 'tests - Python' }
JinjaSandboxTest >> testDunderNames [

	self
		assertEmpty:
			#( '"".__class__' '().__class__' '5 | attr("__class__")' 'lipsum.__globals__' 'cycler.__init__' 'self.__init__'
			   'person.__class__' 'person.greet.__self__' )
		with: { ('person' -> person) }.
	self
		denyExpressions:
			#( '"".__class__.__mro__[1].__subclasses__()' 'lipsum.__globals__["os"]' 'cycler.__init__.__globals__.os.popen("id").read()'
			   'self.__init__.__globals__.__builtins__' '""["__class__"]["__base__"]' )
		with: #(  )
]

{ #category : 'tests' }
JinjaSandboxTest >> testFilesOutsideOfTheDirectory [

	| root |
	root := FileSystem memory root.
	root / 'secret' writeStreamDo: [ :stream | stream << 'secret' ].
	(root / 'templates') ensureCreateDirectory.
	root / 'templates' / 'page' writeStreamDo: [ :stream | stream << 'page' ].
	environment loader: (JinjaFileLoader on: root / 'templates').
	self assert: '{% include "page" %}' renders: 'page'.
	#( '../secret' '/secret' 'page/../../secret' '..' '' ) do: [ :each |
		self assert: each -> (self errorOf: '{% include name %}' with: { ('name' -> each) }) class equals: each -> JinjaTemplateNotFound ]
]

{ #category : 'tests - Python' }
JinjaSandboxTest >> testFormat [
	"CVE-2016-10745"

	self assertExpressions: #( '"{0.real}".format(5)' '5' ).
	self
		denyExpressions:
		#( '"{0.__class__.__mro__}".format(5)' '"{a.__class__.__name__}".format(a=5)' '("{0.__class__.__name__}" | safe).format(5)' )
		with: #(  )
]

{ #category : 'tests - Python' }
JinjaSandboxTest >> testFormatMap [
	"CVE-2019-10906"

	self assertExpressions: #( '"{a.real}".format_map({"a": 5})' '5' ).
	self
		denyExpressions: #( '"{a.__class__.__name__}".format_map({"a": 5})' '("{a.__class__.__name__}" | safe).format_map({"a": 5})' )
		with: #(  )
]

{ #category : 'tests - Python' }
JinjaSandboxTest >> testFormatTakenFromItsString [
	"CVE-2024-56326 and CVE-2025-27516"

	self assert: '{% set f = "{0.real}".format %}{{ f(5) }}' renders: '5'.
	#( '{% set f = "{0.__class__.__name__}".format %}{{ f(5) }}' '{% macro m(f) %}{{ f(5) }}{% endmacro %}{{ m("{0.__class__.__name__}".format) }}'
	   '{{ ("{0.__class__.__name__}" | attr("format"))(5) }}' '{{ (["{0.__class__.__name__}"] | map("attr", "format") | first)(5) }}'
	   '{{ (["{0.__class__.__name__}"] | map(attribute="format") | first)(5) }}' ) do: [ :each |
		self assert: each -> (self errorOf: each with: #(  )) class equals: each -> JinjaSecurityError ]
]

{ #category : 'tests - Pharo' }
JinjaSandboxTest >> testImmutableEnvironment [

	environment isImmutable: true.
	self denyExpressions: #( '[1].append(2)' '{}.update({"a": 1})' '{"a": 1}.pop("a")' ) with: #(  ).
	self assertExpressions: #( '[1].index(1)' '0' '{"a": 1}.get("a")' '1' )
]

{ #category : 'tests - Pharo' }
JinjaSandboxTest >> testMessageInAFilter [

	self
		denyExpressions: #( 'all | map(attribute="delete") | list' 'all | map(attribute="friends.0.delete") | list'
			   'all | sort(attribute="delete")' 'all | groupby("delete")' 'all | sum(attribute="delete")' 'all | selectattr("delete") | list'
			   'all | rejectattr("delete") | list' 'all | unique(attribute="delete") | list' 'all | join(attribute="delete")'
			   'all | max(attribute="delete")' '"{0.delete}".format(all[0])' '"{0[delete]}".format(all[0])' '"{a.delete}".format_map({"a": all[0]})' )
		with: { ('all' -> { person }) }
]

{ #category : 'tests - Pharo' }
JinjaSandboxTest >> testMessageThatIsNotAllowed [

	self
		assert: '{{ person.delete }}'
		with: { ('person' -> person) }
		fails: JinjaSecurityError
		saying: 'the template may not send #delete to an instance of JinjaTestPerson: allow it in the policy of the environment'.
	self
		denyExpressions:
			#( 'person.delete()' 'person["delete"]' 'person | attr("delete")' 'person.friends[0].delete' 'person.delete is defined'
			   'person.delete | default(1)' 'person._secret' )
		with: { ('person' -> person) }
]

{ #category : 'tests - Pharo' }
JinjaSandboxTest >> testReflection [

	self
		denyExpressions:
			#( 'person.class' 'person.perform("delete")' 'person.instVarAt(1)' 'person.become(1)' 'person.halt' 'type.new()' 'type.name'
			   'type.allInstances' 'system.globals' 'context.sender' )
		with: {
				('person' -> person).
				('type' -> JinjaTestPerson).
				('system' -> Smalltalk).
				('context' -> thisContext) }
]

{ #category : 'tests - Pharo' }
JinjaSandboxTest >> testReflectionOfValues [
	"Values of the language have the attributes of Python and no others."

	self assertExpressions:
		#( '"text".class' '' '"text".size' '' '5.class' '' '[1].size' '' '{}.keysDo' '' 'none.isNil' '' '"text" | attr("asSymbol")'
		   '' )
]

{ #category : 'tests - Python' }
JinjaSandboxTest >> testTemplateNames [
	"CVE-2024-56201: the name of a template can hold code for the compiler of Python. Here it is a name and nothing else."

	| name |
	name := '"""{0.__class__}{{ 7 * 7 }}'.
	self useTemplates: { (name -> 'included') }.
	self assert: '{% include name %}' with: { ('name' -> name) } renders: 'included'.
	self
		assert: '{% include name %}'
		with: { ('name' -> (name , '"')) }
		fails: JinjaTemplateNotFound
		saying: name , '"'
]

{ #category : 'tests - Python' }
JinjaSandboxTest >> testUrlizeIsFast [
	"CVE-2020-28493"

	self
		should: [
			self
				assert: '{{ (text | urlize) == text }}'
				with: { ('text' -> ('a@' , (String new: 50000 withAll: $a) , '!')) }
				renders: 'True' ]
		notTakeMoreThan: 5 seconds
]
