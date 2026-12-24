"
I hold the filters of Jinja 3.1.6. Each one is a method whose pragma has the name and the arguments that a template uses. The value on the left of the bar is the first argument.

```smalltalk
(JinjaTemplate fromString: '{{ [3, 1, 2] | sort(reverse=true) | join(""-"") }}') render.
	""'3-2-1'""
```
"
Class {
	#name : 'JinjaFilters',
	#superclass : 'JinjaCallables',
	#category : 'Jinja-Filters',
	#package : 'Jinja',
	#tag : 'Filters'
}

{ #category : 'numbers' }
JinjaFilters >> absoluteOf: aValue [

	<jinjaFilter: 'abs' arguments: #( x #/ )>
	| type number |
	type := aValue jinjaType.
	type isNumeric ifFalse: [ JinjaTypeError signal: 'bad operand type for abs(): ' , (JinjaText quote: (type nameOf: aValue)) ].
	number := type numberFrom: aValue.
	^ (JinjaFloats isNegative: number)
		  ifTrue: [ number negated ]
		  ifFalse: [ number ]
]

{ #category : 'numbers' }
JinjaFilters >> add: aFloat to: aSum [
	"Add what the rounding of each step has lost."

	^ (aFloat = 0.0 or: [ aFloat isNaN or: [ aFloat isInfinite ] ])
		  ifTrue: [ aSum ]
		  ifFalse: [ aSum + aFloat ]
]

{ #category : 'choosing' }
JinjaFilters >> attributeBlockWith: keywords [

	| path |
	keywords keysAndValuesDo: [ :key :value |
			(#( 'attribute' 'default' ) includes: key) ifFalse: [
				JinjaFilterArgumentError signal: 'Unexpected keyword argument ' , (JinjaText quote: key) ] ].
	path := (JinjaAttributePath from: (keywords at: 'attribute') in: run)
		        default: (keywords at: 'default' ifAbsent: [ nil ]);
		        yourself.
	^ [ :each | path valueFor: each ]
]

{ #category : 'objects' }
JinjaFilters >> attributeOf: aValue named: aName [

	<jinjaFilter: 'attr' arguments: #( obj name )>
	| found |
	aName jinjaType keyOf: aName.
	aName jinjaType isText ifFalse: [
		JinjaTypeError signal: 'attribute name must be string, not ' , (JinjaText quote: (aName jinjaType nameOf: aName)) ].
	found := aValue jinjaType attribute: (run textOf: aName) of: aValue in: run.
	^ found == JinjaMissing
		  ifTrue: [ context environment undefinedClass hint: nil object: aValue name: aName ]
		  ifFalse: [ found ]
]

{ #category : 'choosing' }
JinjaFilters >> attributeTestWith: arguments keywords: keywords [

	| path block |
	arguments ifEmpty: [ JinjaFilterArgumentError signal: 'Missing parameter for attribute name' ].
	path := JinjaAttributePath from: arguments first in: run.
	block := self testWith: arguments allButFirst keywords: keywords.
	^ [ :each | block value: (path valueFor: each) ]
]

{ #category : 'html' }
JinjaFilters >> attributesFrom: aValue autospace: aBoolean [

	<jinjaFilter: 'xmlattr' arguments: #( d #( autospace true ) )>
	| parts text |
	parts := OrderedCollection new.
	(self pairsOf: aValue) do: [ :each |
			(each second isNil or: [ each second jinjaType isUndefined ]) ifFalse: [
					self checkAttributeName: each first.
					parts addLast: ('{1}="{2}"' format: {
								 (run escapedTextOf: each first).
								 (run escapedTextOf: each second) }) ] ].
	text := ' ' join: parts.
	((run isTrue: aBoolean) and: [ parts isNotEmpty ]) ifTrue: [ text := ' ' , text ].
	^ self isEscaping
		  ifTrue: [ JinjaMarkup on: text ]
		  ifFalse: [ text ]
]

{ #category : 'lists' }
JinjaFilters >> batch: aValue by: aCount fill: aFillValue [

	<jinjaFilter: 'batch' arguments: #( value linecount #( fill_with nil ) )>
	| iterator row |
	row := OrderedCollection new.
	^ JinjaGenerator on: [
			  | each full |
			  iterator ifNil: [ iterator := run iteratorOf: aValue ].
			  full := nil.
			  [ full isNil and: [ (each := iterator next) ~~ JinjaMissing ] ] whileTrue: [
					  (run does: row size equal: aCount) ifTrue: [
							  full := row.
							  row := OrderedCollection new ].
					  run tick.
					  row addLast: each ].
			  full ifNil: [
					  full := row ifNotEmpty: [ self fill: row to: aCount with: aFillValue ].
					  row := #(  ) ].
			  full isEmpty & row isEmpty
				  ifTrue: [ JinjaMissing ]
				  ifFalse: [ JinjaList withAll: full ] ]
]

{ #category : 'choosing' }
JinjaFilters >> blockFor: aName of: aKind with: arguments keywords: keywords [
	"Answer a block that calls the filter or the test for a value."

	| pairs frame |
	pairs := keywords associations.
	frame := self frame.
	^ [ :each | (self functionFor: aName of: aKind) call: { each } , arguments asArray keywords: pairs in: frame ]
]

{ #category : 'strings' }
JinjaFilters >> capitalize: aValue [

	<jinjaFilter: 'capitalize' arguments: #( s )>
	| text |
	text := run softTextOf: aValue.
	^ text jinjaType capitalize: text in: run
]

{ #category : 'strings' }
JinjaFilters >> center: aValue width: aWidth [

	<jinjaFilter: 'center' arguments: #( value #( width 80 ) )>
	| text |
	text := run softTextOf: aValue.
	^ text jinjaType
		  center: text
		  to: aWidth
		  with: ' '
		  in: run
]

{ #category : 'html' }
JinjaFilters >> checkAttributeName: aValue [

	| type |
	type := aValue jinjaType.
	type isText ifFalse: [
		JinjaTypeError signal: 'expected string or bytes-like object, got ' , (JinjaText quote: (type nameOf: aValue)) ].
	((run textOf: aValue) anySatisfy: [ :each | #( 9 10 11 12 13 32 47 61 62 ) includes: each asInteger ]) ifTrue: [
		JinjaValueError signal: 'Invalid character in attribute name: ' , (run printOf: aValue) ]
]

{ #category : 'strings' }
JinjaFilters >> checkSeparator: aValue [
	"Python looks for the method `join` first, and calls it at the end. A chainable undefined value fails only then."

	| type |
	type := aValue jinjaType.
	type isText ifTrue: [ ^ self ].
	type isUndefined
		ifTrue: [ aValue attribute: 'join' in: run ]
		ifFalse: [ self failAttribute: 'join' of: aValue ]
]

{ #category : 'choosing' }
JinjaFilters >> chooseFrom: aValue with: arguments keywords: keywords byAttribute: attributeBoolean keeping: aBoolean [

	^ self over: aValue do: [
			  | block |
			  block := attributeBoolean
				           ifTrue: [ self attributeTestWith: arguments keywords: keywords ]
				           ifFalse: [ self testWith: arguments keywords: keywords ].
			  [ :iterator | JinjaGenerator on: [ run nextOf: iterator that: [ :each | (run isTrue: (block value: each)) = aBoolean ] ] ] ]
]

{ #category : 'private' }
JinjaFilters >> elementsOf: aValue attribute: anAttribute [
	"Answer the elements, or an attribute of each."

	| path |
	anAttribute ifNil: [ ^ run arrayFrom: aValue ].
	path := JinjaAttributePath from: anAttribute in: run.
	^ (run arrayFrom: aValue) collect: [ :each | path valueFor: each ]
]

{ #category : 'html' }
JinjaFilters >> escape: aValue [

	<jinjaFilter: 'escape' arguments: #( s #/ )>
	<jinjaFilter: 'e' arguments: #( s #/ )>
	^ run escape: aValue
]

{ #category : 'choosing' }
JinjaFilters >> extremeOf: aValue caseSensitive: aBoolean attribute: anAttribute comparing: aSymbol [

	| elements path best bestKey |
	elements := run arrayFrom: aValue.
	elements ifEmpty: [ ^ self undefinedWithHint: 'No aggregated item, sequence was empty.' ].
	path := self pathFor: anAttribute caseSensitive: aBoolean.
	best := elements first.
	bestKey := path valueFor: best.
	elements allButFirstDo: [ :each |
			| key |
			key := path valueFor: each.
			(run is: key related: aSymbol to: bestKey) ifTrue: [
					best := each.
					bestKey := key ] ].
	^ best
]

{ #category : 'private' }
JinjaFilters >> failLength: aString with: anInteger with: aValue [

	JinjaFailedAssertionError signal: (aString format: {
				 anInteger.
				 (run textOf: aValue) })
]

{ #category : 'numbers' }
JinjaFilters >> fileSizeOf: aValue isBinary: aBoolean [

	<jinjaFilter: 'filesizeformat' arguments: #( value #( binary false ) )>
	| size isBinary base unit prefixes index |
	size := aValue jinjaType floatFrom: aValue in: run.
	isBinary := run isTrue: aBoolean.
	base := isBinary
		        ifTrue: [ 1024 ]
		        ifFalse: [ 1000 ].
	size = 1 ifTrue: [ ^ '1 Byte' ].
	size < base ifTrue: [ ^ '{1} Bytes' format: { (JinjaFloats truncate: size) } ].
	prefixes := isBinary
		            ifTrue: [ #( KiB MiB GiB TiB PiB EiB ZiB YiB ) ]
		            ifFalse: [ #( kB MB GB TB PB EB ZB YB ) ].
	index := (1 to: prefixes size) detect: [ :each | size < (base raisedTo: each + 1) ] ifNone: [ prefixes size ].
	unit := base raisedTo: index + 1.
	^ '{1} {2}' format: {
			  (JinjaFloats fixed: base asFloat * size / unit asFloat digits: 1).
			  (prefixes at: index) }
]

{ #category : 'lists' }
JinjaFilters >> fill: aRow to: aCount with: aValue [

	| missing |
	(aValue isNil or: [ (run is: aRow size related: #< to: aCount) not ]) ifTrue: [ ^ aRow ].
	missing := (run integer: aCount) - aRow size.
	run checkSize: missing.
	missing timesRepeat: [ aRow addLast: aValue ].
	^ aRow
]

{ #category : 'lists' }
JinjaFilters >> firstOf: aValue [

	<jinjaFilter: 'first' arguments: #( seq )>
	| first |
	first := (run iteratorOf: aValue) next.
	^ first == JinjaMissing
		  ifTrue: [ self undefinedWithHint: 'No first item, sequence was empty.' ]
		  ifFalse: [ first ]
]

{ #category : 'numbers' }
JinjaFilters >> floatFrom: aValue default: aDefault [

	<jinjaFilter: 'float' arguments: #( value #( default 0.0 ) )>
	^ [ aValue jinjaType floatFrom: aValue in: run ]
		  on: JinjaTypeError , JinjaValueError
		  do: [ aDefault ]
]

{ #category : 'private' }
JinjaFilters >> foldCase: aValue [

	^ aValue jinjaType isText
		  ifTrue: [ aValue jinjaType lowercase: aValue in: run ]
		  ifFalse: [ aValue ]
]

{ #category : 'html' }
JinjaFilters >> forceEscape: aValue [

	<jinjaFilter: 'forceescape' arguments: #( value )>
	^ JinjaMarkup on: (JinjaText escape: (run textOf: aValue))
]

{ #category : 'strings' }
JinjaFilters >> format: aValue with: arguments keywords: keywords [

	<jinjaFilter: 'format' arguments: #( value '*args' '**kwargs' )>
	(arguments isNotEmpty and: [ keywords isNotEmpty ]) ifTrue: [
		JinjaFilterArgumentError signal: 'can''t handle positional and keyword arguments at the same time' ].
	^ run compute: #% of: (run softTextOf: aValue) with: (keywords isEmpty
			   ifTrue: [ arguments ]
			   ifFalse: [ keywords ])
]

{ #category : 'lists' }
JinjaFilters >> group: aValue by: anAttribute default: aDefault caseSensitive: aBoolean [

	<jinjaFilter: 'groupby' arguments: #( value attribute #( default nil ) #( case_sensitive false ) )>
	| path foldsCase groups lastKey |
	foldsCase := (run isTrue: aBoolean) not.
	path := (JinjaAttributePath from: anAttribute in: run)
		        default: aDefault;
		        foldsCase: foldsCase;
		        yourself.
	groups := OrderedCollection new.
	lastKey := JinjaMissing.
	(run sort: (run arrayFrom: aValue) by: [ :each | path valueFor: each ] reversed: false) do: [ :each |
			| key |
			key := path valueFor: each.
			(lastKey ~~ JinjaMissing and: [ run is: lastKey sameAs: key ]) ifFalse: [
					groups addLast: key -> OrderedCollection new.
					lastKey := key ].
			groups last value addLast: each ].
	path foldsCase: false.
	^ JinjaList withAll: (groups collect: [ :each |
				   JinjaGroup
					   with: (foldsCase
							    ifTrue: [ path valueFor: each value first ]
							    ifFalse: [ each key ])
					   with: (JinjaList withAll: each value) ])
]

{ #category : 'strings' }
JinjaFilters >> indent: aValue by: aWidth first: firstBoolean blank: blankBoolean [

	<jinjaFilter: 'indent' arguments: #( s #( width 4 ) #( first false ) #( blank false ) )>
	| indent newline text lines result |
	indent := aWidth jinjaType isText
		          ifTrue: [ aWidth ]
		          ifFalse: [ run compute: #* of: ' ' with: aWidth ].
	aValue jinjaType == JinjaListType instance ifTrue: [ "Python adds the end of a line to the list itself before it finds out."
			run isTrue: blankBoolean.
			JinjaAttributeError signal: '''list'' object has no attribute ''splitlines''' ].
	newline := String lf.
	aValue jinjaType isMarkup ifTrue: [
			indent := run markupOf: indent.
			newline := JinjaMarkup on: newline ].
	text := run compute: #+ of: aValue with: newline.
	lines := text jinjaType linesOf: text withEnds: false in: run.
	result := (run isTrue: blankBoolean)
		          ifTrue: [ self join: lines with: (run compute: #+ of: newline with: indent) ]
		          ifFalse: [ self indentRestOf: lines with: indent newline: newline ].
	^ (run isTrue: firstBoolean)
		  ifTrue: [ run compute: #+ of: indent with: result ]
		  ifFalse: [ result ]
]

{ #category : 'strings' }
JinjaFilters >> indentRestOf: lines with: anIndent newline: aNewline [
	"The first line and the empty ones stay as they are."

	| rest |
	lines size = 1 ifTrue: [ ^ lines first ].
	rest := lines allButFirst collect: [ :each |
			        (run isTrue: each)
				        ifTrue: [ run compute: #+ of: anIndent with: each ]
				        ifFalse: [ each ] ].
	^ run compute: #+ of: lines first with: (run compute: #+ of: aNewline with: (self join: rest with: aNewline))
]

{ #category : 'numbers' }
JinjaFilters >> integerFrom: aValue default: aDefault base: aBase [

	<jinjaFilter: 'int' arguments: #( value #( default 0 ) #( base 10 ) )>
	| type |
	type := aValue jinjaType.
	^ [
		  type isText
			  ifTrue: [ type integerFrom: aValue base: (run integer: aBase) in: run ]
			  ifFalse: [ type integerFrom: aValue in: run ] ]
		  on: JinjaTypeError , JinjaValueError
		  do: [
				  [ JinjaFloats truncate: (type floatFrom: aValue in: run) ]
					  on: JinjaTypeError , JinjaValueError , JinjaOverflowError
					  do: [ aDefault ] ]
]

{ #category : 'strings' }
JinjaFilters >> isBeforeWord: aCharacter [

	^ (JinjaText isSpace: aCharacter) or: [ '-({[<' includes: aCharacter ]
]

{ #category : 'dictionaries' }
JinjaFilters >> itemsOf: aValue [

	<jinjaFilter: 'items' arguments: #( value )>
	^ JinjaGenerator over: [
			  | type |
			  type := aValue jinjaType.
			  type isUndefined
				  ifTrue: [ JinjaSequenceIterator on: #(  ) ]
				  ifFalse: [
						  type isMapping ifFalse: [ JinjaTypeError signal: 'Can only get item pairs from a mapping.' ].
						  JinjaSequenceIterator on: (self pairsOf: aValue) ] ]
]

{ #category : 'lists' }
JinjaFilters >> join: aValue separator: aSeparator attribute: anAttribute [

	<jinjaFilter: 'join' arguments: #( value #( d '' ) #( attribute nil ) )>
	| elements separator |
	self isEscaping ifFalse: [ ^ self joinTexts: aValue separator: aSeparator attribute: anAttribute ].
	elements := self elementsOf: aValue attribute: anAttribute.
	(run isSafe: aSeparator) ifTrue: [
		^ self join: (elements collect: [ :each | run softTextOf: each ]) with: (run softTextOf: aSeparator) ].
	separator := (elements anySatisfy: [ :each | run isSafe: each ])
		             ifTrue: [ run escape: aSeparator ]
		             ifFalse: [ run textOf: aSeparator ].
	^ self
		  join: (elements collect: [ :each |
					   (run isSafe: each)
						   ifTrue: [ each ]
						   ifFalse: [ run textOf: each ] ])
		  with: separator
]

{ #category : 'private' }
JinjaFilters >> join: strings with: aSeparator [

	^ aSeparator jinjaType join: aSeparator with: (JinjaList withAll: strings) in: run
]

{ #category : 'strings' }
JinjaFilters >> joinTexts: aValue separator: aSeparator attribute: anAttribute [
	"With an attribute, Python asks the value for its elements before it reads the separator."

	| separator |
	anAttribute ifNotNil: [ run iteratorOf: aValue ].
	separator := run textOf: aSeparator.
	^ self join: ((self elementsOf: aValue attribute: anAttribute) collect: [ :each | run textOf: each ]) with: separator
]

{ #category : 'objects' }
JinjaFilters >> jsonOf: aValue indent: anIndent [
	"What has a meaning in HTML is written as a code, so that the text can stand in a script or an attribute."

	<jinjaFilter: 'tojson' arguments: #( value #( indent nil ) )>
	| text |
	text := (JinjaJsonWriter in: run)
		        sortsKeys: true;
		        indent: anIndent;
		        textOf: aValue.
	^ JinjaMarkup on: (JinjaText replace: JinjaJsonWriter unsafeCharacters in: text with: [ :each :stream |
				   JinjaText
					   hexadecimal: each asInteger
					   size: 4
					   prefix: '\u'
					   on: stream ])
]

{ #category : 'lists' }
JinjaFilters >> lastOf: aValue [

	<jinjaFilter: 'last' arguments: #( seq )>
	| elements |
	elements := aValue jinjaType reversedElementsOf: aValue in: run.
	elements == JinjaMissing ifTrue: [
		JinjaTypeError signal: ('{1} object is not reversible' format: { (JinjaText quote: (aValue jinjaType nameOf: aValue)) }) ].
	^ elements ifEmpty: [ self undefinedWithHint: 'No last item, sequence was empty.' ] ifNotEmpty: [ elements first ]
]

{ #category : 'html' }
JinjaFilters >> linkUrlsIn: aValue limit: aLimit isNoFollow: aBoolean target: aTarget rel: aRel schemes: schemes [

	<jinjaFilter: 'urlize' arguments:
	#( value #( trim_url_limit nil ) #( nofollow false ) #( target nil ) #( rel nil ) #( extra_schemes nil ) )>
	| text |
	text := (JinjaUrlizer in: run)
		        limit: aLimit;
		        rel: (self relFrom: aRel isNoFollow: aBoolean) target: aTarget;
		        extraSchemes: schemes;
		        textOf: (run escapedTextOf: aValue).
	^ self isEscaping
		  ifTrue: [ JinjaMarkup on: text ]
		  ifFalse: [ text ]
]

{ #category : 'lists' }
JinjaFilters >> listFrom: aValue [

	<jinjaFilter: 'list' arguments: #( value )>
	^ JinjaList withAll: (run arrayFrom: aValue)
]

{ #category : 'strings' }
JinjaFilters >> lowercase: aValue [

	<jinjaFilter: 'lower' arguments: #( s )>
	| text |
	text := run softTextOf: aValue.
	^ text jinjaType lowercase: text in: run
]

{ #category : 'choosing' }
JinjaFilters >> map: aValue with: arguments keywords: keywords [

	<jinjaFilter: 'map' arguments: #( value '*args' '**kwargs' )>
	<jinjaChanges>
	^ self over: aValue do: [
			  | block |
			  block := self mapBlockWith: arguments keywords: keywords.
			  [ :iterator |
				  JinjaGenerator on: [
						  | each |
						  each := iterator next.
						  each == JinjaMissing
							  ifTrue: [ each ]
							  ifFalse: [ block value: each ] ] ] ]
]

{ #category : 'choosing' }
JinjaFilters >> mapBlockWith: arguments keywords: keywords [

	(arguments isEmpty and: [ keywords includesKey: 'attribute' ]) ifTrue: [ ^ self attributeBlockWith: keywords ].
	arguments ifEmpty: [ JinjaFilterArgumentError signal: 'map requires a filter argument' ].
	^ self
		  blockFor: arguments first
		  of: #filters
		  with: arguments allButFirst
		  keywords: keywords
]

{ #category : 'html' }
JinjaFilters >> markSafe: aValue [

	<jinjaFilter: 'safe' arguments: #( value )>
	^ run markupOf: aValue
]

{ #category : 'choosing' }
JinjaFilters >> maximumOf: aValue caseSensitive: aBoolean attribute: anAttribute [

	<jinjaFilter: 'max' arguments: #( value #( case_sensitive false ) #( attribute nil ) )>
	^ self
		  extremeOf: aValue
		  caseSensitive: aBoolean
		  attribute: anAttribute
		  comparing: #>
]

{ #category : 'choosing' }
JinjaFilters >> minimumOf: aValue caseSensitive: aBoolean attribute: anAttribute [

	<jinjaFilter: 'min' arguments: #( value #( case_sensitive false ) #( attribute nil ) )>
	^ self
		  extremeOf: aValue
		  caseSensitive: aBoolean
		  attribute: anAttribute
		  comparing: #<
]

{ #category : 'choosing' }
JinjaFilters >> over: aValue do: aBlock [
	"Answer a generator that starts when its first element is asked for. The block prepares the arguments of the filter, and answers a block that makes the iterator from the one of the value. A wrong argument is seen before a value without elements, and not at all when the value is empty."

	^ JinjaGenerator over: [
			  (run isTrue: aValue)
				  ifTrue: [ aBlock value value: (run iteratorOf: aValue) ]
				  ifFalse: [ JinjaSequenceIterator on: #(  ) ] ]
]

{ #category : 'dictionaries' }
JinjaFilters >> pairsOf: aValue [
	"Answer the pairs of a mapping."

	aValue jinjaType isMapping ifFalse: [ self failAttribute: 'items' of: aValue ].
	^ aValue associations asArray collect: [ :each | JinjaTuple with: each key asJinjaValue with: each value asJinjaValue ]
]

{ #category : 'private' }
JinjaFilters >> pathFor: anAttribute caseSensitive: aBoolean [

	^ (JinjaAttributePath from: anAttribute in: run)
		  foldsCase: (run isTrue: aBoolean) not;
		  yourself
]

{ #category : 'objects' }
JinjaFilters >> prettyPrint: aValue [

	<jinjaFilter: 'pprint' arguments: #( value )>
	^ (JinjaPrettyPrinter in: run) textOf: aValue
]

{ #category : 'choosing' }
JinjaFilters >> randomOf: aValue [

	<jinjaFilter: 'random' arguments: #( seq )>
	<jinjaChanges>
	| size type found |
	size := run sizeOf: aValue.
	size = 0 ifTrue: [ ^ self undefinedWithHint: 'No random item, sequence was empty.' ].
	type := aValue jinjaType.
	type isMapping ifTrue: [ JinjaKeyError signal: 'a random item can only be taken from a sequence, not from a dict' ].
	found := type at: (SharedRandom globalGenerator nextInteger: size) - 1 of: aValue in: run.
	found == JinjaMissing ifTrue: [
		JinjaTypeError signal: ('{1} object is not subscriptable' format: { (JinjaText quote: (type nameOf: aValue)) }) ].
	^ found
]

{ #category : 'choosing' }
JinjaFilters >> reject: aValue with: arguments keywords: keywords [

	<jinjaFilter: 'reject' arguments: #( value '*args' '**kwargs' )>
	<jinjaChanges>
	^ self
		  chooseFrom: aValue
		  with: arguments
		  keywords: keywords
		  byAttribute: false
		  keeping: false
]

{ #category : 'choosing' }
JinjaFilters >> rejectByAttribute: aValue with: arguments keywords: keywords [

	<jinjaFilter: 'rejectattr' arguments: #( value '*args' '**kwargs' )>
	<jinjaChanges>
	^ self
		  chooseFrom: aValue
		  with: arguments
		  keywords: keywords
		  byAttribute: true
		  keeping: false
]

{ #category : 'private' }
JinjaFilters >> relFrom: aValue isNoFollow: aBoolean [
	"Answer the words of the attribute `rel` of a link, each one once and in their order."

	| words |
	words := JinjaDict new.
	(aValue isNotNil and: [ run isTrue: aValue ]) ifTrue: [
			(JinjaText splitWords: (run textOf: aValue) limit: -1) do: [ :each |
					run tick.
					words at: each put: nil ] ].
	(run isTrue: aBoolean) ifTrue: [ words at: 'nofollow' put: nil ].
	words at: 'noopener' put: nil.
	^ ' ' join: (run sort: words keys by: nil reversed: false)
]

{ #category : 'strings' }
JinjaFilters >> replaceIn: aValue old: anOldValue new: aNewValue count: aCount [

	<jinjaFilter: 'replace' arguments: #( s old new #( count nil ) )>
	| text old new |
	self isEscaping
		ifTrue: [
				new := run softTextOf: aNewValue.
				old := run softTextOf: anOldValue.
				text := ((run isSafe: anOldValue) or: [ (run isSafe: aNewValue) and: [ (run isSafe: aValue) not ] ])
					        ifTrue: [ run escape: aValue ]
					        ifFalse: [ run softTextOf: aValue ] ]
		ifFalse: [
				text := run textOf: aValue.
				old := run textOf: anOldValue.
				new := run textOf: aNewValue ].
	^ text jinjaType
		  in: text
		  replace: old
		  with: new
		  limit: (aCount ifNil: [ -1 ])
		  in: run
]

{ #category : 'collections' }
JinjaFilters >> reverse: aValue [

	<jinjaFilter: 'reverse' arguments: #( value )>
	| type elements |
	type := aValue jinjaType.
	type isText ifTrue: [
			^ run
				  slice: aValue
				  from: nil
				  to: nil
				  by: -1 ].
	elements := type reversedElementsOf: aValue in: run.
	elements == JinjaMissing ifFalse: [
			^ (JinjaSequenceIterator on: elements)
				  pythonName: (type reverseIteratorNameOf: aValue);
				  yourself ].
	^ [ JinjaList withAll: (run arrayFrom: aValue) reversed ]
		  on: JinjaTypeError
		  do: [ JinjaFilterArgumentError signal: 'argument must be iterable' ]
]

{ #category : 'numbers' }
JinjaFilters >> round: aValue precision: aPrecision method: aName [

	<jinjaFilter: 'round' arguments: #( value #( precision 0 ) #( method 'common' ) )>
	(run does: aName equal: 'common') ifTrue: [ ^ self round: aValue to: aPrecision ].
	(run does: aName equal: 'ceil') ifTrue: [ ^ self round: aValue precision: aPrecision with: [ :number | number ceiling ] ].
	(run does: aName equal: 'floor') ifTrue: [ ^ self round: aValue precision: aPrecision with: [ :number | number floor ] ].
	JinjaFilterArgumentError signal: 'method must be common, ceil or floor'
]

{ #category : 'numbers' }
JinjaFilters >> round: aValue precision: aPrecision with: aBlock [

	| scale scaled type |
	scale := run compute: #'**' of: 10 with: aPrecision.
	scaled := run compute: #* of: aValue with: scale.
	type := scaled jinjaType.
	type isNumeric ifFalse: [ JinjaTypeError signal: 'must be real number, not ' , (type nameOf: scaled) ].
	^ run compute: #/ of: (aBlock value: (JinjaFloats finite: (type numberFrom: scaled))) with: scale
]

{ #category : 'numbers' }
JinjaFilters >> round: aValue to: aPrecision [

	| type number |
	type := aValue jinjaType.
	type isNumeric ifFalse: [ JinjaTypeError signal: ('type {1} doesn''t define __round__ method' format: { (type nameOf: aValue) }) ].
	number := type numberFrom: aValue.
	^ aPrecision
		  ifNil: [ JinjaFloats round: (JinjaFloats exact: (JinjaFloats finite: number)) ]
		  ifNotNil: [ JinjaFloats round: number to: (run integer: aPrecision) ]
]

{ #category : 'choosing' }
JinjaFilters >> select: aValue with: arguments keywords: keywords [

	<jinjaFilter: 'select' arguments: #( value '*args' '**kwargs' )>
	<jinjaChanges>
	^ self
		  chooseFrom: aValue
		  with: arguments
		  keywords: keywords
		  byAttribute: false
		  keeping: true
]

{ #category : 'choosing' }
JinjaFilters >> selectByAttribute: aValue with: arguments keywords: keywords [

	<jinjaFilter: 'selectattr' arguments: #( value '*args' '**kwargs' )>
	<jinjaChanges>
	^ self
		  chooseFrom: aValue
		  with: arguments
		  keywords: keywords
		  byAttribute: true
		  keeping: true
]

{ #category : 'lists' }
JinjaFilters >> sizeOf: aValue [

	<jinjaFilter: 'length' arguments: #( obj #/ )>
	<jinjaFilter: 'count' arguments: #( obj #/ )>
	^ run sizeOf: aValue
]

{ #category : 'lists' }
JinjaFilters >> slice: aValue into: aCount fill: aFillValue [

	<jinjaFilter: 'slice' arguments: #( value slices #( fill_with nil ) )>
	^ JinjaGenerator over: [
			  | elements count size longer start index |
			  elements := run arrayFrom: aValue.
			  size := run compute: #'//' of: elements size with: aCount.
			  longer := run compute: #% of: elements size with: aCount.
			  count := run integer: aCount.
			  start := 1.
			  index := 0.
			  JinjaGenerator on: [
					  | end part |
					  index >= count
						  ifTrue: [ JinjaMissing ]
						  ifFalse: [
								  end := start + size - (index < longer
									          ifTrue: [ 0 ]
									          ifFalse: [ 1 ]).
								  part := elements copyFrom: start to: end.
								  (aFillValue isNotNil and: [ index >= longer ]) ifTrue: [ part := part copyWith: aFillValue ].
								  start := end + 1.
								  index := index + 1.
								  JinjaList withAll: part ] ] ]
]

{ #category : 'lists' }
JinjaFilters >> sort: aValue reversed: aBoolean caseSensitive: caseBoolean attribute: anAttribute [

	<jinjaFilter: 'sort' arguments: #( value #( reverse false ) #( case_sensitive false ) #( attribute nil ) )>
	| paths foldsCase |
	foldsCase := (run isTrue: caseBoolean) not.
	paths := JinjaAttributePath allFrom: anAttribute in: run.
	paths do: [ :each | each foldsCase: foldsCase ].
	^ JinjaList withAll: (run
			   sort: (run arrayFrom: aValue)
			   by: [ :each | JinjaList withAll: (paths collect: [ :path | path valueFor: each ]) ]
			   reversed: (run isTrue: aBoolean))
]

{ #category : 'dictionaries' }
JinjaFilters >> sortDictionary: aValue caseSensitive: caseBoolean by: aName reversed: aBoolean [

	<jinjaFilter: 'dictsort' arguments: #( value #( case_sensitive false ) #( by 'key' ) #( reverse false ) )>
	| index pairs reverses |
	index := (run does: aName equal: 'key')
		         ifTrue: [ 1 ]
		         ifFalse: [
				         (run does: aName equal: 'value') ifFalse: [
					         JinjaFilterArgumentError signal: 'You can only sort by either "key" or "value"' ].
				         2 ].
	pairs := self pairsOf: aValue.
	reverses := run isTrue: aBoolean.
	^ JinjaList withAll: (run
			   sort: pairs
			   by: [ :each |
					   (run isTrue: caseBoolean)
						   ifTrue: [ each at: index ]
						   ifFalse: [ self foldCase: (each at: index) ] ]
			   reversed: reverses)
]

{ #category : 'strings' }
JinjaFilters >> stringFrom: aValue [

	<jinjaFilter: 'string' arguments: #( s )>
	^ run softTextOf: aValue
]

{ #category : 'html' }
JinjaFilters >> stripTags: aValue [

	<jinjaFilter: 'striptags' arguments: #( value )>
	^ JinjaText stripTags: (run textOf: aValue) in: run
]

{ #category : 'numbers' }
JinjaFilters >> sum: aValue attribute: anAttribute start: aStart [

	<jinjaFilter: 'sum' arguments: #( iterable #( attribute nil ) #( start 0 ) )>
	| sum rest |
	aStart jinjaType isText ifTrue: [ JinjaTypeError signal: 'sum() can''t sum strings [use ''''.join(seq) instead]' ].
	sum := aStart.
	rest := 0.0.
	(self elementsOf: aValue attribute: anAttribute) do: [ :each |
			(sum isFloat and: [ each isFloat ])
				ifFalse: [
						(sum isFloat and: [ each jinjaType isIntegral ]) ifFalse: [
								sum := self add: rest to: sum.
								rest := 0.0 ].
						sum := run compute: #+ of: sum with: each ]
				ifTrue: [
						| next |
						next := sum + each.
						rest := rest + (sum abs >= each abs
							         ifTrue: [ sum - next + each ]
							         ifFalse: [ each - next + sum ]).
						sum := next ] ].
	^ self add: rest to: sum
]

{ #category : 'choosing' }
JinjaFilters >> testWith: arguments keywords: keywords [

	^ arguments ifEmpty: [ [ :each | each ] ] ifNotEmpty: [
			  self
				  blockFor: arguments first
				  of: #tests
				  with: arguments allButFirst
				  keywords: keywords ]
]

{ #category : 'strings' }
JinjaFilters >> titlecase: aValue [

	<jinjaFilter: 'title' arguments: #( s )>
	| text |
	text := run textOf: aValue.
	^ String new: text size streamContents: [ :stream |
			  | start end |
			  start := 1.
			  [ start <= text size ] whileTrue: [
					  end := start.
					  [ end <= text size and: [ (self isBeforeWord: (text at: end)) not ] ] whileTrue: [ end := end + 1 ].
					  end > start ifTrue: [
							  stream
								  nextPutAll: (JinjaUnicode uppercase: (text copyFrom: start to: start));
								  nextPutAll: (JinjaUnicode lowercase: (text copyFrom: start + 1 to: end - 1)) ].
					  end <= text size ifTrue: [ stream nextPut: (text at: end) ].
					  start := end + 1 ] ]
]

{ #category : 'strings' }
JinjaFilters >> trim: aValue characters: aString [

	<jinjaFilter: 'trim' arguments: #( value #( chars nil ) )>
	| text |
	text := run softTextOf: aValue.
	^ text jinjaType strip: text of: aString in: run
]

{ #category : 'strings' }
JinjaFilters >> truncate: aValue to: aLength killWords: aBoolean end: anEnd leeway: aLeeway [

	<jinjaFilter: 'truncate' arguments: #( s #( length 255 ) #( killwords false ) #( end '...' ) #( leeway nil ) )>
	| leeway endSize cut |
	leeway := aLeeway ifNil: [ 5 ].
	endSize := run sizeOf: anEnd.
	(run is: aLength related: #'>=' to: endSize) ifFalse: [
		self failLength: 'expected length >= {1}, got {2}' with: endSize with: aLength ].
	(run is: leeway related: #'>=' to: 0) ifFalse: [ self failLength: 'expected leeway >= {1}, got {2}' with: 0 with: leeway ].
	(run is: (run sizeOf: aValue) related: #'<=' to: (run compute: #+ of: aLength with: leeway)) ifTrue: [ ^ aValue ].
	cut := run
		       slice: aValue
		       from: nil
		       to: (run compute: #- of: aLength with: endSize)
		       by: nil.
	(run isTrue: aBoolean) ifFalse: [
			cut jinjaType isText ifFalse: [ self failAttribute: 'rsplit' of: cut ].
			cut := (cut jinjaType
				        splitBack: cut
				        by: ' '
				        limit: 1
				        in: run) first ].
	^ run compute: #+ of: cut with: anEnd
]

{ #category : 'choosing' }
JinjaFilters >> uniqueIn: aValue caseSensitive: aBoolean attribute: anAttribute [

	<jinjaFilter: 'unique' arguments: #( value #( case_sensitive false ) #( attribute nil ) )>
	^ JinjaGenerator over: [
			  | path seen iterator |
			  path := self pathFor: anAttribute caseSensitive: aBoolean.
			  seen := JinjaDict new.
			  iterator := run iteratorOf: aValue.
			  JinjaGenerator on: [
					  run nextOf: iterator that: [ :each |
							  | key isNew |
							  key := path valueFor: each.
							  isNew := (seen includesKey: key) not.
							  isNew ifTrue: [ seen at: key put: true ].
							  isNew ] ] ]
]

{ #category : 'strings' }
JinjaFilters >> uppercase: aValue [

	<jinjaFilter: 'upper' arguments: #( s )>
	| text |
	text := run softTextOf: aValue.
	^ text jinjaType uppercase: text in: run
]

{ #category : 'strings' }
JinjaFilters >> urlEncode: aValue [

	<jinjaFilter: 'urlencode' arguments: #( value )>
	| type pairs |
	type := aValue jinjaType.
	(type isText or: [ (type isIterable: aValue) not ]) ifTrue: [ ^ self urlQuote: aValue isPart: false ].
	pairs := type isMapping
		         ifTrue: [ self pairsOf: aValue ]
		         ifFalse: [ (run arrayFrom: aValue) collect: [ :each | run unpack: each into: 2 ] ].
	^ '&' join: (pairs collect: [ :each |
				   String streamContents: [ :stream |
					   stream << (self urlQuote: each first isPart: true) << '=' << (self urlQuote: each second isPart: true) ] ])
]

{ #category : 'strings' }
JinjaFilters >> urlQuote: aValue isPart: aBoolean [
	"In a part of a query a slash is written as a number, and a space as a plus."

	| bytes |
	bytes := (run textOf: aValue) utf8Encoded.
	run checkSize: bytes size.
	^ String new: bytes size streamContents: [ :stream |
			  bytes do: [ :byte |
					  | character |
					  character := byte asCharacter.
					  (byte < 128 and: [ character isAlphaNumeric or: [ '_.-~' includes: character ] ])
						  ifTrue: [ stream nextPut: character ]
						  ifFalse: [
								  (character = $/ and: [ aBoolean not ])
									  ifTrue: [ stream nextPut: character ]
									  ifFalse: [
											  (character = Character space and: [ aBoolean ])
												  ifTrue: [ stream nextPut: $+ ]
												  ifFalse: [
														  stream
															  nextPut: $%;
															  nextPutAll: ((byte printStringBase: 16) padLeftTo: 2 with: $0) ] ] ] ] ]
]

{ #category : 'objects' }
JinjaFilters >> value: aValue default: aDefault isBoolean: aBoolean [

	<jinjaFilter: 'default' arguments: #( value #( default_value '' ) #( boolean false ) )>
	<jinjaFilter: 'd' arguments: #( value #( default_value '' ) #( boolean false ) )>
	^ (aValue jinjaType isUndefined or: [ (run isTrue: aBoolean) and: [ (run isTrue: aValue) not ] ])
		  ifTrue: [ aDefault ]
		  ifFalse: [ aValue ]
]

{ #category : 'strings' }
JinjaFilters >> wordCountOf: aValue [

	<jinjaFilter: 'wordcount' arguments: #( s )>
	| count isInside |
	count := 0.
	isInside := false.
	(run textOf: aValue) do: [ :each |
			| isWord |
			isWord := JinjaText isWord: each.
			(isWord and: [ isInside not ]) ifTrue: [ count := count + 1 ].
			isInside := isWord ].
	^ count
]

{ #category : 'strings' }
JinjaFilters >> wrap: aValue width: aWidth breaksWords: wordsValue separator: aSeparator breaksHyphens: hyphensValue [

	<jinjaFilter: 'wordwrap' arguments:
	#( s #( width 79 ) #( break_long_words true ) #( wrapstring nil ) #( break_on_hyphens true ) )>
	| separator wrapper lines |
	separator := aSeparator ifNil: [ context environment newline ].
	self checkSeparator: separator.
	aValue jinjaType isText ifFalse: [ self failAttribute: 'splitlines' of: aValue ].
	lines := JinjaText linesOf: (run textOf: aValue) withEnds: false.
	(lines isNotEmpty and: [ run compare: aWidth with: 0 symbol: #'<=' ]) ifTrue: [
		JinjaValueError signal: ('invalid width {1} (must be > 0)' format: { (run printOf: aWidth) }) ].
	separator jinjaType isText ifFalse: [ separator failIn: run ].
	lines ifEmpty: [ ^ self join: #(  ) with: separator ].
	wrapper := (JinjaTextWrapper width: (aWidth jinjaType numberFrom: aWidth))
		           run: run;
		           breaksLongWords: wordsValue;
		           breaksOnHyphens: hyphensValue;
		           yourself.
	^ self
		  join: (lines collect: [ :each |
					   run tick.
					   self join: (wrapper linesOf: each) with: separator ])
		  with: separator
]
