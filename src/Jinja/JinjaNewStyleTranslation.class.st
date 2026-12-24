"
I am a function of JinjaTranslations that puts the variables into the translation. I get them by name, and know two more: `num`, the number that decides between the singular and the plural, and `context`.

The translation is safe where the template escapes its output, so that only the variables are escaped.
"
Class {
	#name : 'JinjaNewStyleTranslation',
	#superclass : 'JinjaObject',
	#instVars : [
		'function',
		'name'
	],
	#category : 'Jinja-Extensions',
	#package : 'Jinja',
	#tag : 'Extensions'
}

{ #category : 'instance creation' }
JinjaNewStyleTranslation class >> on: aFunction name: aString [

	^ self new setFunction: aFunction name: aString
]

{ #category : 'accessing' }
JinjaNewStyleTranslation class >> parameters [
	"Answer the names of the arguments, by function."

	^ Dictionary newFromPairs:
		  #( 'gettext' #( 'text' ) 'ngettext' #( 'singular' 'plural' 'num' ) 'pgettext' #( 'context' 'text' ) 'npgettext' #( 'context'
		        'singular' 'plural' 'num' ) )
]

{ #category : 'template' }
JinjaNewStyleTranslation >> call: arguments keywords: keywords in: aFrame [

	| run parameters variables text |
	run := aFrame run.
	parameters := self class parameters at: name.
	arguments size = parameters size ifFalse: [
			JinjaTypeError signal: ('{1}() takes {2} positional arguments but {3} were given' format: {
						 name.
						 parameters size.
						 arguments size }) ].
	variables := JinjaDict withAll: keywords.
	parameters with: arguments do: [ :key :value |
		((#( 'num' 'context' ) includes: key) and: [ (variables includesKey: key) not ]) ifTrue: [ variables at: key put: value ] ].
	text := function jinjaType
		        call: function
		        with: arguments
		        keywords: #(  )
		        in: aFrame.
	aFrame escapes ifTrue: [ text := run markupOf: text ].
	^ run compute: #% of: text with: variables
]

{ #category : 'testing' }
JinjaNewStyleTranslation >> isCallable [

	^ true
]

{ #category : 'accessing' }
JinjaNewStyleTranslation >> pythonName [

	^ 'function'
]

{ #category : 'initialization' }
JinjaNewStyleTranslation >> setFunction: aFunction name: aString [

	function := aFunction.
	name := aString
]
