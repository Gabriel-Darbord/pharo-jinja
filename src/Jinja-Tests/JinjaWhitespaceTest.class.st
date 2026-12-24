"
I test what happens to the space around the tags.
"
Class {
	#name : 'JinjaWhitespaceTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Language',
	#package : 'Jinja-Tests',
	#tag : 'Language'
}

{ #category : 'tests' }
JinjaWhitespaceTest >> assertLines: aString render: expected [

	self assert: (self lf: aString) renders: (self lf: expected)
]

{ #category : 'tests' }
JinjaWhitespaceTest >> lf: aString [
	"A backslash is a new line here."

	^ aString copyReplaceAll: '\' with: String lf
]

{ #category : 'tests' }
JinjaWhitespaceTest >> testLastNewLine [

	self assertLines: 'a\\' render: 'a\'.
	environment syntax keepTrailingNewline: true.
	self assertLines: 'a\\' render: 'a\\'
]

{ #category : 'tests' }
JinjaWhitespaceTest >> testLineStatements [

	environment syntax
		lineStatementPrefix: '%';
		lineCommentPrefix: '##'.
	self
		assertLines: '<ul>\% for x in [1, 2]:\  <li>{{ x }}</li> ## not shown\% endfor\</ul>'
		render: '<ul>\  <li>1</li>\  <li>2</li>\</ul>'
]

{ #category : 'tests' }
JinjaWhitespaceTest >> testLstripBlocks [

	environment syntax lstripBlocks: true.
	self assertLines: 'x\  {% if true %}\  a  {% endif %}\  {{ 1 }}  {# c #}' render: 'x\\  a  \  1  '.
	self assertLines: '    {%+ if true %}a{% endif %}' render: '    a'
]

{ #category : 'tests' }
JinjaWhitespaceTest >> testMinusRemovesTheSpace [

	self assertLines: 'a \ {%- if true -%} \ b \ {%- endif %} c {{- 1 -}} d {#- x -#} e' render: 'ab c1de'
]

{ #category : 'tests' }
JinjaWhitespaceTest >> testNewlineSequence [

	environment syntax newlineSequence: String crlf.
	self assert: 'a' , String lf , 'b' , String cr , 'c' renders: 'a' , String crlf , 'b' , String crlf , 'c'
]

{ #category : 'tests' }
JinjaWhitespaceTest >> testOtherDelimiters [

	environment syntax
		blockStart: '<%';
		blockEnd: '%>';
		variableStart: '${';
		variableEnd: '}';
		commentStart: '<!--';
		commentEnd: '-->'.
	self assert: '<% for x in [{1: 2}] %>${ x[1] }<!-- no --><% endfor %>{{ }}' renders: '2{{ }}'
]

{ #category : 'tests' }
JinjaWhitespaceTest >> testPlusKeepsTheLine [

	environment syntax trimBlocks: true.
	self assertLines: '{% if true +%}\a{% endif %}' render: '\a'
]

{ #category : 'tests' }
JinjaWhitespaceTest >> testSpaceStays [

	self assertLines: '{% if true %}\  a\{% endif %}\b' render: '\  a\\b'
]

{ #category : 'tests' }
JinjaWhitespaceTest >> testTrimBlocks [

	environment syntax trimBlocks: true.
	self assertLines: '{% if true %}\a\{% endif %}\b\{# c #}\d{{ 1 }}\e' render: 'a\b\d1\e'
]
