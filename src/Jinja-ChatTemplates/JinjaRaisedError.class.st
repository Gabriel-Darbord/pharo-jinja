"
A chat template refuses a conversation, with `raise_exception`. My message is the one of the template.

```smalltalk
[ (JinjaChatTemplate fromString: '{{ raise_exception(""No system message, please"") }}') conversation
	user: 'Hello';
	text ] on: JinjaRaisedError do: [ :error | error messageText ]
	""'No system message, please'""
```
"
Class {
	#name : 'JinjaRaisedError',
	#superclass : 'JinjaRuntimeError',
	#category : 'Jinja-ChatTemplates-Language',
	#package : 'Jinja-ChatTemplates',
	#tag : 'Language'
}

{ #category : 'accessing' }
JinjaRaisedError class >> pythonName [

	^ 'TemplateError'
]
