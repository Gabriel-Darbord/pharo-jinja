"
I hold the functions that every template can call: `range`, `dict`, `namespace`, `cycler`, `joiner` and `lipsum`.

```smalltalk
(JinjaTemplate fromString: '{{ range(3) | list }} {{ dict(a=1) }}') render.
	""'[0, 1, 2] {&#39;a&#39;: 1}'""
```
"
Class {
	#name : 'JinjaGlobals',
	#superclass : 'JinjaCallables',
	#category : 'Jinja-Filters',
	#package : 'Jinja',
	#tag : 'Filters'
}

{ #category : 'accessing' }
JinjaGlobals class >> words [
	"Answer the words for a text without a meaning. They are the ones of Jinja."

	^ ' ' split:
		  'a ac accumsan ad adipiscing aenean aliquam aliquet amet ante aptent arcu at auctor augue bibendum blandit class commodo condimentum congue consectetuer consequat conubia convallis cras cubilia cum curabitur curae cursus dapibus diam dictum dictumst dignissim dis dolor donec dui duis egestas eget eleifend elementum elit enim erat eros est et etiam eu euismod facilisi facilisis fames faucibus felis fermentum feugiat fringilla fusce gravida habitant habitasse hac hendrerit hymenaeos iaculis id imperdiet in inceptos integer interdum ipsum justo lacinia lacus laoreet lectus leo libero ligula litora lobortis lorem luctus maecenas magna magnis malesuada massa mattis mauris metus mi molestie mollis montes morbi mus nam nascetur natoque nec neque netus nibh nisi nisl non nonummy nostra nulla nullam nunc odio orci ornare parturient pede pellentesque penatibus per pharetra phasellus placerat platea porta porttitor posuere potenti praesent pretium primis proin pulvinar purus quam quis quisque rhoncus ridiculus risus rutrum sagittis sapien scelerisque sed sem semper senectus sit sociis sociosqu sodales sollicitudin suscipit suspendisse taciti tellus tempor tempus tincidunt torquent tortor tristique turpis ullamcorper ultrices ultricies urna ut varius vehicula vel velit venenatis vestibulum vitae vivamus viverra volutpat vulputate'
]

{ #category : 'helpers' }
JinjaGlobals >> cyclerOf: items [

	<jinjaGlobal: 'cycler' arguments: #( '*items' )>
	items ifEmpty: [ JinjaRuntimeError signal: 'at least one item has to be provided' ].
	^ JinjaCycler on: items
]

{ #category : 'collections' }
JinjaGlobals >> dictionaryWith: arguments keywords: keywords [

	<jinjaGlobal: 'dict' arguments: #( '*args' '**kwargs' )>
	| dictionary |
	arguments size > 1 ifTrue: [ JinjaTypeError signal: ('dict expected at most 1 argument, got {1}' format: { arguments size }) ].
	dictionary := JinjaDict new.
	arguments do: [ :each | run addTo: dictionary from: each asJinjaValue ].
	run addTo: dictionary from: keywords.
	^ dictionary
]

{ #category : 'helpers' }
JinjaGlobals >> joinerWith: aValue [

	<jinjaGlobal: 'joiner' arguments: #( #( sep ', ' ) )>
	^ JinjaJoiner with: aValue
]

{ #category : 'lorem ipsum' }
JinjaGlobals >> loremIpsum: aCount isHtml: aBoolean from: aMinimum to: aMaximum [
	"Answer a text without a meaning, to look at a page before its real text is there."

	<jinjaGlobal: 'lipsum' arguments: #( #( n 5 ) #( html true ) #( min 20 ) #( max 100 ) )>
	| count paragraphs first last |
	first := run integer: aMinimum.
	last := run integer: aMaximum.
	count := run integer: aCount.
	count > 0 ifTrue: [
			last > first ifFalse: [
					JinjaValueError signal: ('empty range for randrange() ({1}, {2}, {3})' format: {
								 first.
								 last.
								 (last - first) }) ].
			run checkSize: count ].
	paragraphs := (1 to: count) collect: [ :each | self paragraphOf: (self randomFrom: first to: last) ].
	(run isTrue: aBoolean) ifFalse: [ ^ String lf , String lf join: paragraphs ].
	^ JinjaMarkup on: (String lf join: (paragraphs collect: [ :each | '<p>{1}</p>' format: { each } ]))
]

{ #category : 'collections' }
JinjaGlobals >> namespaceWith: arguments keywords: keywords [

	<jinjaGlobal: 'namespace' arguments: #( '*args' '**kwargs' )>
	| namespace |
	namespace := JinjaNamespace new.
	run addTo: namespace attributes from: (self dictionaryWith: arguments keywords: keywords).
	^ namespace
]

{ #category : 'lorem ipsum' }
JinjaGlobals >> paragraphOf: aSize [

	| words last lastComma lastStop isFirst parts |
	words := self class words.
	lastComma := lastStop := 0.
	isFirst := true.
	run checkSize: aSize * 8.
	parts := (0 to: aSize - 1) collect: [ :index |
			         | word |
			         [ (word := words atRandom) = last ] whileTrue.
			         last := word.
			         isFirst ifTrue: [ word := word capitalized ].
			         isFirst := false.
			         index - (self randomFrom: 3 to: 8) > lastComma ifTrue: [
					         lastComma := index.
					         lastStop := lastStop + 2.
					         word := word , ',' ].
			         index - (self randomFrom: 10 to: 20) > lastStop ifTrue: [
					         lastComma := lastStop := index.
					         word := word , '.'.
					         isFirst := true ].
			         word ].
	parts ifEmpty: [ ^ '.' ].
	^ ((' ' join: parts) trimRight: [ :each | each = $, or: [ each = $. ] ]) , '.'
]

{ #category : 'lorem ipsum' }
JinjaGlobals >> randomFrom: anInteger to: anotherInteger [
	"Answer a random number that is smaller than the second one."

	^ anInteger + (SharedRandom globalGenerator nextInteger: anotherInteger - anInteger) - 1
]

{ #category : 'collections' }
JinjaGlobals >> rangeWith: arguments [

	<jinjaGlobal: 'range' arguments: #( '*args' )>
	| numbers range step |
	arguments ifEmpty: [ JinjaTypeError signal: 'range expected at least 1 argument, got 0' ].
	arguments size > 3 ifTrue: [ JinjaTypeError signal: ('range expected at most 3 arguments, got {1}' format: { arguments size }) ].
	numbers := arguments asArray collect: [ :each | run integer: each ].
	step := numbers at: 3 ifAbsent: [ 1 ].
	step = 0 ifTrue: [ JinjaValueError signal: 'range() arg 3 must not be zero' ].
	range := numbers size = 1
		         ifTrue: [ JinjaRange from: 0 to: numbers first by: 1 ]
		         ifFalse: [ JinjaRange from: numbers first to: numbers second by: step ].
	range size > run limits maximumRange ifTrue: [
			JinjaOverflowError signal:
				('Range too big. The sandbox blocks ranges larger than MAX_RANGE ({1}).' format: { run limits maximumRange }) ].
	^ range
]
