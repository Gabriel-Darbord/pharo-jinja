"
I test where a chat template and its special tokens come from. All files are in memory.
"
Class {
	#name : 'JinjaChatTemplateTest',
	#superclass : 'TestCase',
	#instVars : [
		'directory'
	],
	#category : 'Jinja-Tests-Chat',
	#package : 'Jinja-Tests',
	#tag : 'Chat'
}

{ #category : 'running' }
JinjaChatTemplateTest >> setUp [

	super setUp.
	directory := FileSystem memory root / 'model'.
	directory ensureCreateDirectory
]

{ #category : 'tests' }
JinjaChatTemplateTest >> testConfiguration [

	| template |
	self
		write:
		'{"chat_template": "{{ bos_token }}{{ messages[0].content }}{{ eos_token }}", "bos_token": "<s>", "eos_token": {"__type": "AddedToken", "content": "</s>"}, "add_bos_token": true, "pad_token": null}'
		to: 'tokenizer_config.json'.
	template := JinjaChatTemplate fromFile: directory / 'tokenizer_config.json'.
	self assert: (self textOf: template) equals: '<s>hi</s>'.
	self assert: template specialTokens keys asArray equals: #( 'bos_token' 'eos_token' )
]

{ #category : 'tests' }
JinjaChatTemplateTest >> testMoreTemplateFiles [

	| template |
	self write: 'default' to: 'chat_template.jinja'.
	self write: 'for search' to: 'additional_chat_templates/search.jinja'.
	template := JinjaChatTemplate fromDirectory: directory.
	self assert: template names equals: #( 'default' 'search' ).
	self
		assert: (template conversation
				 user: 'hi';
				 templateName: 'search';
				 text)
		equals: 'for search'
]

{ #category : 'tests' }
JinjaChatTemplateTest >> testNoTemplate [

	self
		should: [ self textOf: (JinjaChatTemplate fromDirectory: directory) ]
		raise: JinjaValueError
		whoseDescriptionIncludes: 'no chat template'
		description: 'a directory without a template'.
	self
		should: [
				(JinjaChatTemplate fromString: 'x') conversation
					user: 'hi';
					templateName: 'other';
					text ]
		raise: JinjaValueError
		whoseDescriptionIncludes: 'default'
		description: 'the error names the templates that there are'
]

{ #category : 'tests' }
JinjaChatTemplateTest >> testTemplateFile [

	self write: '{{ messages[0].role }}{{ bos_token }}' to: 'chat_template.jinja'.
	self assert: (self textOf: (JinjaChatTemplate fromFile: directory / 'chat_template.jinja')) equals: 'user'
]

{ #category : 'tests' }
JinjaChatTemplateTest >> testTemplateFileIsUsedBeforeConfiguration [

	self write: '{"chat_template": "old", "bos_token": "<s>"}' to: 'tokenizer_config.json'.
	self write: '{{ bos_token }}new' to: 'chat_template.jinja'.
	self assert: (self textOf: (JinjaChatTemplate fromDirectory: directory)) equals: '<s>new'
]

{ #category : 'tests' }
JinjaChatTemplateTest >> testTemplateForTools [

	| template |
	template := JinjaChatTemplate fromConfiguration:
		            (JinjaJsonReader read:
			             '{"chat_template": [{"name": "default", "template": "plain"}, {"name": "tool_use", "template": "tools"}]}').
	self assert: (self textOf: template) equals: 'plain'.
	self
		assert: (template conversation
				 user: 'hi';
				 tools: #(  );
				 text)
		equals: 'tools'
]

{ #category : 'tests' }
JinjaChatTemplateTest >> testTokensInTheirOwnFile [
	"Only an old configuration, which does not have `added_tokens_decoder`, is completed."

	self write: '{"bos_token": "[B]"}' to: 'special_tokens_map.json'.
	self write: '{"chat_template": "{{ bos_token }}", "bos_token": "<s>"}' to: 'tokenizer_config.json'.
	self assert: (self textOf: (JinjaChatTemplate fromDirectory: directory)) equals: '[B]'.
	self write: '{"chat_template": "{{ bos_token }}", "bos_token": "<s>", "added_tokens_decoder": {}}' to: 'tokenizer_config.json'.
	self assert: (self textOf: (JinjaChatTemplate fromDirectory: directory)) equals: '<s>'
]

{ #category : 'tests' }
JinjaChatTemplateTest >> testTokensOfOneModel [

	| template |
	template := JinjaChatTemplate fromConfiguration: (JinjaJsonReader read:
			             '{"chat_template": "{{ image_token }}{{ video_token }}", "image_token": "<i>", "extra_special_tokens": {"video_token": "<v>"}}').
	self assert: (self textOf: template) equals: '<i><v>'
]

{ #category : 'private' }
JinjaChatTemplateTest >> textOf: aTemplate [

	^ (aTemplate conversation: { {
			   ('role' -> 'user').
			   ('content' -> 'hi') } }) text
]

{ #category : 'private' }
JinjaChatTemplateTest >> write: aString to: aPath [

	| file |
	file := directory resolve: aPath.
	file parent ensureCreateDirectory.
	file writeStreamDo: [ :stream | stream nextPutAll: aString ]
]
