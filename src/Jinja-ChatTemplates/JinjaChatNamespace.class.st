"
I am what `namespace()` gives in a chat template. As in Python's `transformers`, I refuse a name that starts with an underscore.
"
Class {
	#name : 'JinjaChatNamespace',
	#superclass : 'JinjaNamespace',
	#category : 'Jinja-ChatTemplates-Language',
	#package : 'Jinja-ChatTemplates',
	#tag : 'Language'
}

{ #category : 'accessing' }
JinjaChatNamespace >> at: aString put: aValue [

	(aString jinjaType isText and: [ aString beginsWith: '_' ]) ifTrue: [
			JinjaSecurityError signal:
				('Chat templates cannot store underscore-prefixed attributes on a namespace, but got {1}. Please rename the attribute.'
					 format: { (JinjaText quote: aString) }) ].
	^ super at: aString put: aValue
]
