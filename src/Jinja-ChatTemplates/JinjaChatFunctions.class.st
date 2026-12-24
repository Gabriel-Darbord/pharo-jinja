"
I have the functions and the filter that chat templates find in Python's `transformers`, and that Jinja has not or has in another form.
"
Class {
	#name : 'JinjaChatFunctions',
	#superclass : 'JinjaCallables',
	#category : 'Jinja-ChatTemplates-Language',
	#package : 'Jinja-ChatTemplates',
	#tag : 'Language'
}

{ #category : 'filters' }
JinjaChatFunctions >> jsonOf: aValue isAscii: isAscii indent: anIndent separators: separators sortsKeys: sortsKeys [
	"Unlike the filter of Jinja, this one is Python's `json.dumps`: it escapes nothing for HTML."

	<jinjaFilter: 'tojson' arguments: #( x #( ensure_ascii false ) #( indent nil ) #( separators nil ) #( sort_keys false ) )>
	| writer |
	writer := (JinjaJsonWriter in: run)
		          isAscii: (run isTrue: isAscii);
		          sortsKeys: (run isTrue: sortsKeys);
		          indent: anIndent;
		          yourself.
	separators ifNotNil: [
			| pair |
			pair := (run unpack: separators into: 2) collect: [ :each | self separatorFrom: each ].
			writer itemSeparator: pair first keySeparator: pair second ].
	^ writer textOf: aValue
]

{ #category : 'functions' }
JinjaChatFunctions >> namespaceWith: arguments keywords: keywords [

	<jinjaGlobal: 'namespace' arguments: #( '*args' '**kwargs' )>
	| namespace |
	namespace := JinjaChatNamespace new.
	(context globals dictionaryWith: arguments keywords: keywords) keysAndValuesDo: [ :key :value | namespace at: key put: value ].
	^ namespace
]

{ #category : 'functions' }
JinjaChatFunctions >> raise: aValue [

	<jinjaGlobal: 'raise_exception' arguments: #( message )>
	JinjaRaisedError signal: (run textOf: aValue)
]

{ #category : 'private' }
JinjaChatFunctions >> separatorFrom: aValue [

	aValue jinjaType isText ifFalse: [
		JinjaTypeError signal: ('a separator must be str, not {1}' format: { (aValue jinjaType nameOf: aValue) }) ].
	^ run textOf: aValue
]

{ #category : 'functions' }
JinjaChatFunctions >> timeNow: aFormat [

	<jinjaGlobal: 'strftime_now' arguments: #( format )>
	aFormat jinjaType isText ifFalse: [
		JinjaTypeError signal: ('strftime() argument 1 must be str, not {1}' format: { (aFormat jinjaType nameOf: aFormat) }) ].
	^ JinjaTimeFormat format: (run textOf: aFormat) at: context environment now
]
