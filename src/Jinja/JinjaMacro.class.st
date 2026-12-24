"
I am a macro of a template, or the body of a `call` block, which is the `caller` of the macro that it calls. I remember the frame in which I was written, because my body can read its variables.

```smalltalk
(JinjaTemplate fromString: '{% macro bold(text) %}<b>{{ text }}</b>{% endmacro %}{{ bold(""tea"") }}') render.
	""'<b>tea</b>'""
```
"
Class {
	#name : 'JinjaMacro',
	#superclass : 'JinjaObject',
	#instVars : [
		'node',
		'frame'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JinjaMacro class >> of: aCallableNode in: aFrame [

	^ self new setNode: aCallableNode frame: aFrame
]

{ #category : 'accessing' }
JinjaMacro >> argumentNames [

	<jinjaAttribute: 'arguments'>
	^ JinjaTuple withAll: node argumentNames
]

{ #category : 'private' }
JinjaMacro >> bind: arguments keywords: keywords in: aFrame [
	"Give each parameter its value. The rules are those of `jinja2.runtime.Macro`."

	| named hasCaller |
	named := JinjaDict new.
	keywords do: [ :each |
			aFrame run tick.
			named at: each key put: each value ].
	hasCaller := node declaresCaller.
	node arguments withIndexDo: [ :each :index |
			aFrame
				at: (node argumentIndexes at: index)
				put: (arguments at: index ifAbsent: [ named removeKey: each name ifAbsent: [ JinjaMissing ] ]) ].
	node callerIndex ifNotNil: [ :index | aFrame at: index put: (self callerFrom: named in: aFrame run) ].
	node keywordsIndex
		ifNil: [ named keys ifNotEmpty: [ :names | self failWithKeywords: names ] ]
		ifNotNil: [ :index | aFrame at: index put: named ].
	self bindMore: arguments in: aFrame
]

{ #category : 'private' }
JinjaMacro >> bindMore: arguments in: aFrame [

	| size |
	size := node arguments size.
	node moreIndex ifNotNil: [ :index |
		^ aFrame at: index put: (JinjaTuple withAll: (arguments allButFirst: (size min: arguments size))) ].
	arguments size > size ifTrue: [
			JinjaTypeError signal: ('macro {1} takes not more than {2} argument(s)' format: {
						 self quotedName.
						 size }) ]
]

{ #category : 'template' }
JinjaMacro >> call: arguments keywords: keywords in: aFrame [
	"The result is safe when the place of the call escapes, wherever I come from."

	| run inner text |
	run := aFrame run.
	inner := node routine frameIn: run context: frame context outer: frame.
	self bind: arguments keywords: keywords in: inner.
	text := run capture: [ run enter: node routine do: [ node runBodyIn: inner ] ].
	^ aFrame escapes
		  ifTrue: [ JinjaMarkup on: text ]
		  ifFalse: [ text ]
]

{ #category : 'private' }
JinjaMacro >> callerFrom: aDictionary in: aRun [

	^ (aDictionary removeKey: 'caller' ifAbsent: [ nil ]) ifNil: [
		  aRun environment undefinedClass hint: 'No caller defined' object: JinjaMissing name: 'caller' ]
]

{ #category : 'private' }
JinjaMacro >> failWithKeywords: names [

	(names includes: 'caller') ifTrue: [
			JinjaTypeError signal:
				('macro {1} was invoked with two values for the special caller argument. This is most likely a bug.' format:
					 { self quotedName }) ].
	JinjaTypeError signal: ('macro {1} takes no keyword argument {2}' format: {
				 self quotedName.
				 (JinjaText quote: names first) })
]

{ #category : 'testing' }
JinjaMacro >> isCallable [

	^ true
]

{ #category : 'accessing' }
JinjaMacro >> name [

	<jinjaAttribute: 'name'>
	^ node name
]

{ #category : 'template' }
JinjaMacro >> printTemplateOn: aStream in: aRun [

	aStream
		nextPutAll: '<Macro ';
		nextPutAll: (self name ifNil: [ 'anonymous' ] ifNotNil: [ :name | JinjaText quote: name ]);
		nextPut: $>
]

{ #category : 'accessing' }
JinjaMacro >> pythonModule [

	^ 'jinja2.runtime.'
]

{ #category : 'accessing' }
JinjaMacro >> pythonName [

	^ 'Macro'
]

{ #category : 'private' }
JinjaMacro >> quotedName [

	^ self name ifNil: [ 'None' ] ifNotNil: [ :name | JinjaText quote: name ]
]

{ #category : 'initialization' }
JinjaMacro >> setNode: aCallableNode frame: aFrame [

	node := aCallableNode.
	frame := aFrame
]

{ #category : 'accessing' }
JinjaMacro >> takesMore [

	<jinjaAttribute: 'catch_varargs'>
	^ node moreIndex isNotNil
]

{ #category : 'accessing' }
JinjaMacro >> takesMoreKeywords [

	<jinjaAttribute: 'catch_kwargs'>
	^ node keywordsIndex isNotNil
]

{ #category : 'accessing' }
JinjaMacro >> usesCaller [

	<jinjaAttribute: 'caller'>
	^ node usesCaller
]
