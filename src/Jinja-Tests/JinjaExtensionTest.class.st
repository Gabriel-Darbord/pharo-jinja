"
I test the tags do, break, continue and debug.
"
Class {
	#name : 'JinjaExtensionTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Environment',
	#package : 'Jinja-Tests',
	#tag : 'Environment'
}

{ #category : 'tests' }
JinjaExtensionTest >> testAsynchronousPartIsRefused [

	self
		should: [ environment templateFromString: '{% async for x in y %}{% endfor %}' ]
		raise: JinjaSyntaxError
]

{ #category : 'tests' }
JinjaExtensionTest >> testDebug [

	| text |
	environment addExtension: JinjaDebugging new.
	text := self render: '{% debug %}' with: { ('price' -> 5) }.
	self assert: (text includesSubstring: '''price'': 5').
	self assert: (text includesSubstring: '''upper''')
]

{ #category : 'tests' }
JinjaExtensionTest >> testDo [

	environment addExtension: JinjaExpressionStatements new.
	self assert: '{% set l = [1] %}{% do l.append(2) %}{{ l }}' renders: '[1, 2]'
]

{ #category : 'tests' }
JinjaExtensionTest >> testLoopControls [

	environment addExtension: JinjaLoopControls new.
	self
		assert: '{% for i in range(9) %}{% if i == 1 %}{% continue %}{% elif i == 3 %}{% break %}{% endif %}{{ i }}{% endfor %}'
		renders: '02'.
	self
		assert:
		'{% for a in [1, 2] %}{% for b in [1, 2, 3] %}{% if b == 2 %}{% break %}{% endif %}{{ a }}{{ b }} {% endfor %}{% endfor %}'
		renders: '11 21 '
]

{ #category : 'tests' }
JinjaExtensionTest >> testTagsAreOffWithoutTheirExtension [

	self assert: '{% do x %}' fails: JinjaSyntaxError saying: 'Encountered unknown tag ''do''.'.
	self
		assert: '{% for i in [1] %}{% break %}{% endfor %}'
		fails: JinjaSyntaxError
		saying:
		'Encountered unknown tag ''break''. Jinja was looking for the following tags: ''endfor'' or ''else''. The innermost block that needs to be closed is ''for''.'
]
