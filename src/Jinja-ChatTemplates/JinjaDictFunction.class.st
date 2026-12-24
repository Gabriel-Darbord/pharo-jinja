"
I am `dict` in a chat template. A template can call me, or my method `fromkeys`.
"
Class {
	#name : 'JinjaDictFunction',
	#superclass : 'JinjaObject',
	#category : 'Jinja-ChatTemplates-Language',
	#package : 'Jinja-ChatTemplates',
	#tag : 'Language'
}

{ #category : 'template' }
JinjaDictFunction >> call: arguments keywords: keywords in: aFrame [

	^ aFrame context globals dictionaryWith: arguments keywords: (JinjaDict withAll: keywords)
]

{ #category : 'methods' }
JinjaDictFunction >> dictionaryWithKeys: arguments in: aRun [

	<jinjaMethod: 'fromkeys' arguments: #( '*args' )>
	| dictionary |
	(arguments size between: 1 and: 2) ifFalse: [
		JinjaTypeError signal: ('fromkeys expected 1 or 2 arguments, got {1}' format: { arguments size }) ].
	dictionary := JinjaDict new.
	(aRun arrayFrom: arguments first) do: [ :each |
			aRun tick.
			dictionary at: each put: (arguments at: 2 ifAbsent: [ nil ]) ].
	^ dictionary
]

{ #category : 'testing' }
JinjaDictFunction >> isCallable [

	^ true
]

{ #category : 'template' }
JinjaDictFunction >> perform: aMember of: aReceiver arguments: arguments in: aFrame [
	"My method goes over a value of the template, so it needs the rendering too."

	^ self perform: aMember selector withArguments: (arguments copyWith: aFrame run)
]

{ #category : 'accessing' }
JinjaDictFunction >> pythonName [

	^ 'TemplateDict'
]
