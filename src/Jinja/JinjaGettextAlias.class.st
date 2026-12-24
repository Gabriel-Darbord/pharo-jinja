"
I am the function `_` of JinjaTranslations. I call the `gettext` that the template sees where it calls me.
"
Class {
	#name : 'JinjaGettextAlias',
	#superclass : 'JinjaObject',
	#category : 'Jinja-Extensions',
	#package : 'Jinja',
	#tag : 'Extensions'
}

{ #category : 'template' }
JinjaGettextAlias >> call: arguments keywords: keywords in: aFrame [

	| function |
	function := aFrame callContext at: 'gettext'.
	^ function jinjaType
		  call: function
		  with: arguments
		  keywords: keywords
		  in: aFrame
]

{ #category : 'testing' }
JinjaGettextAlias >> isCallable [

	^ true
]

{ #category : 'accessing' }
JinjaGettextAlias >> pythonName [

	^ 'function'
]
