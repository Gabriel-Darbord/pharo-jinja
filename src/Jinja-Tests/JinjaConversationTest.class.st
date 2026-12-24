"
I test the text of a conversation, with what a chat template can use and what it refuses.
"
Class {
	#name : 'JinjaConversationTest',
	#superclass : 'TestCase',
	#category : 'Jinja-Tests-Chat',
	#package : 'Jinja-Tests',
	#tag : 'Chat'
}

{ #category : 'private' }
JinjaConversationTest >> conversation: aString [

	^ (JinjaChatTemplate fromString: aString) conversation
]

{ #category : 'private' }
JinjaConversationTest >> should: aBlock raise: anErrorClass saying: aString [

	self
		should: aBlock
		raise: anErrorClass
		whoseDescriptionIncludes: aString
		description: 'expected an error about: ' , aString
]

{ #category : 'private' }
JinjaConversationTest >> simple [

	^ self conversation:
		  '{% for m in messages %}<{{ m.role }}>{{ m.content }}</>{% endfor %}{% if add_generation_prompt %}<assistant>{% endif %}'
]

{ #category : 'tests - continuing' }
JinjaConversationTest >> testContinue [

	| conversation |
	conversation := self simple.
	conversation
		user: 'hi';
		assistant: 'I am '.
	self assert: conversation textToContinue equals: '<user>hi</><assistant>I am '
]

{ #category : 'tests - continuing' }
JinjaConversationTest >> testContinueParts [

	self
		assert: ((self conversation: '{% for part in messages[0].content %}({{ part.text }}){% endfor %}')
				 assistant: {
						 {
							 ('type' -> 'text').
							 ('text' -> 'a') }.
						 {
							 ('type' -> 'text').
							 ('text' -> 'b') } };
				 textToContinue)
		equals: '(a)(b'
]

{ #category : 'tests - continuing' }
JinjaConversationTest >> testContinueReasoning [

	self
		assert: ((self conversation: '<think>{{ messages[0].thinking }}</think>{{ messages[0].content }}')
				 add: {
						 ('role' -> 'assistant').
						 ('content' -> 'x').
						 ('reasoning_content' -> 'well') };
				 textToContinue: 'reasoning_content')
		equals: '<think>well'
]

{ #category : 'tests - continuing' }
JinjaConversationTest >> testContinueTrimmed [
	"The template takes the spaces away, and so must the end of the text."

	self
		assert: ((self conversation: '[{{ messages[0].content | trim }}]')
				 assistant: ' I am ';
				 textToContinue)
		equals: '[I am'
]

{ #category : 'tests - continuing' }
JinjaConversationTest >> testContinueWhatIsNotThere [

	self
		should: [
				self simple
					add: { ('role' -> 'assistant') };
					textToContinue ]
		raise: JinjaValueError
		saying: 'has no "content" to continue'.
	self
		should: [
				self simple
					assistant: 'x';
					textToContinue: 'other' ]
		raise: JinjaValueError
		saying: 'has no "other"'.
	self
		should: [
				(self conversation: '{# content #}')
					assistant: 'x';
					textToContinue ]
		raise: JinjaValueError
		saying: 'does not appear in the chat'.
	self
		should: [
				(self conversation: '{{ messages }}')
					assistant: 'x';
					textToContinue ]
		raise: JinjaValueError
		saying: 'not an accepted field'
]

{ #category : 'tests - functions' }
JinjaConversationTest >> testDictionary [

	self
		assert: ((self conversation: '{{ dict([("a", 1)], b=2) }}{{ dict.fromkeys("xy", 0) }}')
				 user: 'hi';
				 text)
		equals: '{''a'': 1, ''b'': 2}{''x'': 0, ''y'': 0}'
]

{ #category : 'tests - generation' }
JinjaConversationTest >> testGeneratedIntervals [

	| conversation text parts |
	conversation := self conversation:
		                '{% for m in messages %}{% if m.role == "assistant" %}{% generation %}{{ m.content }}.{% endgeneration %}{% else %}{{ m.content }}?{% endif %}{% endfor %}'.
	conversation
		user: 'who';
		assistant: 'me';
		user: 'and';
		assistant: 'you'.
	text := conversation text.
	self assert: text equals: 'who?me.and?you.'.
	parts := conversation generatedIntervals collect: [ :each | text copyFrom: each first to: each last ] as: Array.
	self assert: parts equals: #( 'me.' 'you.' )
]

{ #category : 'tests - generation' }
JinjaConversationTest >> testGenerationKeepsItsVariables [
	"As in a macro, what is set inside is not seen outside."

	self
		assert: ((self conversation: '{% set x = 1 %}{% generation %}{% set x = 2 %}{{ x }}{% endgeneration %}{{ x }}')
				 user: 'hi';
				 text)
		equals: '21'
]

{ #category : 'tests - generation' }
JinjaConversationTest >> testGenerationWithoutEnd [

	self
		should: [
				(self conversation: '{% generation %}x')
					user: 'hi';
					text ]
		raise: JinjaSyntaxError
		saying: 'endgeneration'
]

{ #category : 'tests - functions' }
JinjaConversationTest >> testJson [

	#( '{{ {"b": "<e>", "a": [1, 2.0, none, true]} | tojson }}' '{"b": "<e>", "a": [1, 2.0, null, true]}'
	   '{{ {"b": 1, "a": "\u00e9"} | tojson(ensure_ascii=true, separators=(",", ":"), sort_keys=true) }}'
	   '{"a":"\u00e9","b":1}' '{{ [1] | tojson(indent=1) | replace("\n", "|") }}' '[| 1|]' ) pairsDo: [ :source :expected |
			self
				assert: ((self conversation: source)
						 user: 'hi';
						 text)
				equals: expected ]
]

{ #category : 'tests - functions' }
JinjaConversationTest >> testLoopControls [

	self
		assert: ((self conversation:
					  '{% for i in range(9) %}{% if i == 1 %}{% continue %}{% endif %}{% if i == 4 %}{% break %}{% endif %}{{ i }}{% endfor %}')
				 user: 'hi';
				 text)
		equals: '023'
]

{ #category : 'tests - texts' }
JinjaConversationTest >> testMessagesAreDictionariesOrAssociations [

	self
		assert: (self simple
				 add: {
						 ('role' -> 'user').
						 ('content' -> 'a') };
				 add: {
						 ('role' -> 'user').
						 ('content' -> 'b') } asDictionary;
				 text)
		equals: '<user>a</><user>b</>'
]

{ #category : 'tests - functions' }
JinjaConversationTest >> testNamespace [

	self
		assert: ((self conversation: '{% set n = namespace(x=1) %}{% for i in [1, 2] %}{% set n.x = n.x + i %}{% endfor %}{{ n.x }}')
				 user: 'hi';
				 text)
		equals: '4'.
	#( '{{ namespace(_x=1) }}' '{% set n = namespace() %}{% set n._x = 1 %}' ) do: [ :each |
			self
				should: [
						(self conversation: each)
							user: 'hi';
							text ]
				raise: JinjaSecurityError
				saying: 'underscore-prefixed' ]
]

{ #category : 'tests - texts' }
JinjaConversationTest >> testNilIsLeftOut [

	self
		assert: ((self conversation: '{{ messages[0] }}')
				 add: {
						 ('role' -> 'user').
						 ('content' -> nil).
						 ('x' -> #( nil )) };
				 text)
		equals: '{''role'': ''user'', ''x'': [None]}'
]

{ #category : 'tests - functions' }
JinjaConversationTest >> testNow [

	| conversation |
	conversation := self conversation: '{{ strftime_now("%d %b %Y") }}'.
	conversation template environment clock: [ DateAndTime year: 2026 month: 1 day: 3 ].
	self
		assert: (conversation
				 user: 'hi';
				 text)
		equals: '03 Jan 2026'
]

{ #category : 'tests - texts' }
JinjaConversationTest >> testObjectsOfTheProgramAreHidden [

	self
		assert: ((self conversation: '{{ messages[0].content }}{{ x }}')
				 user: Object new;
				 at: 'x' put: Object;
				 text)
		equals: '<Object><Object class>'
]

{ #category : 'tests - functions' }
JinjaConversationTest >> testRaise [

	| error |
	error := [
		         (self conversation: (String lf join: #( 'a' '{{ raise_exception("no " ~ 1) }}' )))
			         user: 'hi';
			         text ]
		         on: JinjaRaisedError
		         do: [ :each | each ].
	self assert: error messageText equals: 'no 1'.
	self assert: error pythonName equals: 'TemplateError'.
	self assert: error lineNumber equals: 2
]

{ #category : 'tests - texts' }
JinjaConversationTest >> testReasoningHasEachName [

	self
		assert: ((self conversation: '{{ messages[0] }}')
				 add: {
						 ('role' -> 'assistant').
						 ('reasoning' -> 'so') };
				 text)
		equals: '{''thinking'': ''so'', ''role'': ''assistant'', ''reasoning'': ''so'', ''reasoning_content'': ''so''}'
]

{ #category : 'tests - texts' }
JinjaConversationTest >> testTemplateChangesNoMessage [

	| conversation |
	conversation := self conversation: '{% set _ = messages.append(1) %}'.
	conversation user: 'hi'.
	self should: [ conversation text ] raise: JinjaSecurityError
]

{ #category : 'tests - texts' }
JinjaConversationTest >> testTextAndPrompt [

	| conversation |
	conversation := self simple.
	conversation
		system: 'brief';
		user: 'hi'.
	self assert: conversation text equals: '<system>brief</><user>hi</>'.
	self assert: conversation prompt equals: '<system>brief</><user>hi</><assistant>'
]

{ #category : 'tests - texts' }
JinjaConversationTest >> testToolsAndDocuments [

	| conversation |
	conversation := self conversation: '{{ tools | tojson }}{{ documents | tojson }}'.
	conversation user: 'hi'.
	self assert: conversation text equals: 'nullnull'.
	conversation
		tools: { {
				('name' -> 'add').
				('parameters' -> { ('type' -> 'object') }) } };
		documents: { {
				('title' -> 'A').
				('text' -> '<b>') } }.
	self assert: conversation text equals: '[{"name": "add", "parameters": {"type": "object"}}][{"title": "A", "text": "<b>"}]'
]

{ #category : 'tests - texts' }
JinjaConversationTest >> testVariables [

	| conversation |
	conversation := self conversation: '{{ enable_thinking }}{{ bos_token }}'.
	conversation template specialTokenAt: 'bos_token' put: '<s>'.
	conversation user: 'hi'.
	self assert: conversation text equals: '<s>'.
	conversation
		at: 'enable_thinking' put: false;
		at: 'bos_token' put: '[B]'.
	self assert: conversation text equals: 'False[B]'.
	self should: [ conversation at: 'messages' put: #(  ) ] raise: JinjaValueError
]

{ #category : 'tests - wrong' }
JinjaConversationTest >> testWrongConversations [

	self should: [ self simple text ] raise: JinjaValueError saying: 'empty conversation'.
	self
		should: [
				self simple
					add: 'hi';
					text ]
		raise: JinjaTypeError
		saying: 'should be dictionaries'.
	self
		should: [
				self simple
					user: 'hi';
					tools: #( 'add' );
					text ]
		raise: JinjaValueError
		saying: 'JSON schema'.
	self
		should: [
				self simple
					user: 'hi';
					documents: #( 'a' );
					text ]
		raise: JinjaTypeError
		saying: 'list of dicts'
]
