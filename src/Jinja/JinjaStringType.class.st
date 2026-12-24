"
I am `str`. My methods with a pragma are those that a template can call on a string.
"
Class {
	#name : 'JinjaStringType',
	#superclass : 'JinjaSequenceType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'operators' }
JinjaStringType >> add: aValue with: anotherValue in: aRun [

	| type left right |
	type := anotherValue jinjaType.
	(type isText and: [ type isMarkup not ]) ifFalse: [ ^ JinjaMissing ].
	left := self stringOf: aValue.
	right := type stringOf: anotherValue.
	aRun checkSize: left size + right size.
	^ left , right
]

{ #category : 'values' }
JinjaStringType >> argument: aValue orFail: aString in: aRun [
	"Answer the string of an argument that becomes a part of the result."

	^ self string: aValue orFail: aString
]

{ #category : 'testing' }
JinjaStringType >> canFold [

	^ true
]

{ #category : 'methods - case' }
JinjaStringType >> capitalize: aValue in: aRun [

	<jinjaMethod: 'capitalize' arguments: #(  )>
	^ self result: (JinjaUnicode capitalize: (self stringOf: aValue))
]

{ #category : 'methods - padding' }
JinjaStringType >> center: aValue to: aWidth with: aFill in: aRun [

	<jinjaMethod: 'center' arguments: #( width #( fillchar ' ' ) #/ )>
	| width missing left |
	width := aRun integer: aWidth.
	missing := width - (self stringOf: aValue) size max: 0.
	left := missing // 2 + (missing bitAnd: (width bitAnd: 1)).
	^ self
		  pad: aValue
		  left: left
		  right: missing - left
		  with: (self fillArgument: aFill in: aRun)
		  in: aRun
]

{ #category : 'methods - changing' }
JinjaStringType >> codeOfKey: aValue [

	| type |
	type := aValue jinjaType.
	type isIntegral ifTrue: [ ^ aValue ].
	type isText ifFalse: [ JinjaTypeError signal: 'keys in translate table must be strings or integers' ].
	(type stringOf: aValue) size = 1 ifFalse: [ JinjaValueError signal: 'string keys in translate table must be of length 1' ].
	^ (type stringOf: aValue) first asInteger
]

{ #category : 'accessing' }
JinjaStringType >> copyOf: aValue at: aRange [

	| string |
	string := self stringOf: aValue.
	^ self result: (aRange step = 1
			   ifTrue: [ string copyFrom: aRange start + 1 to: (aRange stop max: aRange start) ]
			   ifFalse: [
			   String new: aRange size streamContents: [ :stream | aRange do: [ :each | stream nextPut: (string at: each + 1) ] ] ])
]

{ #category : 'collections' }
JinjaStringType >> does: aValue contain: anotherValue in: aRun [

	| type |
	type := anotherValue jinjaType.
	type isText ifFalse: [ self fail: '''in <string>'' requires string as left operand, not {1}' with: (type nameOf: anotherValue) ].
	^ self does: (self stringOf: aValue) include: (type stringOf: anotherValue)
]

{ #category : 'methods - searching' }
JinjaStringType >> does: aValue end: aPart from: start to: stop in: aRun [

	<jinjaMethod: 'endswith' arguments: #( suffix #( start nil ) #( end nil ) #/ )>
	| parts |
	parts := self partsFrom: aPart for: 'endswith' in: aRun.
	^ (self
		   in: aValue
		   from: start
		   to: stop
		   do: [ :string :first :last |
				   parts anySatisfy: [ :each |
						   | part |
						   part := self partFrom: each asJinjaValue for: 'endswith'.
						   first + part size - 1 <= last and: [ JinjaText does: string have: part at: last - part size + 1 ] ] ]
		   run: aRun) ifNil: [ false ]
]

{ #category : 'comparing' }
JinjaStringType >> does: aValue equal: anotherValue in: aRun [

	| type |
	type := anotherValue jinjaType.
	^ type isText and: [ (self stringOf: aValue) = (type stringOf: anotherValue) ]
]

{ #category : 'comparing' }
JinjaStringType >> does: aString include: aPart [

	^ (JinjaText
		   indexOf: aPart
		   in: aString
		   from: 1
		   to: aString size) > 0
]

{ #category : 'methods - searching' }
JinjaStringType >> does: aValue start: aPart from: start to: stop in: aRun [

	<jinjaMethod: 'startswith' arguments: #( prefix #( start nil ) #( end nil ) #/ )>
	| parts |
	parts := self partsFrom: aPart for: 'startswith' in: aRun.
	^ (self
		   in: aValue
		   from: start
		   to: stop
		   do: [ :string :first :last |
				   parts anySatisfy: [ :each |
						   | part |
						   part := self partFrom: each asJinjaValue for: 'startswith'.
						   first + part size - 1 <= last and: [ JinjaText does: string have: part at: first ] ] ]
		   run: aRun) ifNil: [ false ]
]

{ #category : 'accessing' }
JinjaStringType >> elementAt: anIndex of: aValue [

	^ self result: ((self stringOf: aValue) at: anIndex) asString
]

{ #category : 'accessing' }
JinjaStringType >> elementsOf: aValue [

	^ self stringOf: aValue
]

{ #category : 'methods - formatting' }
JinjaStringType >> encode: aValue as: anEncoding errors: aString in: aRun [

	<jinjaMethod: 'encode' arguments: #( #( encoding 'utf-8' ) #( errors 'strict' ) )>
	JinjaUnsupportedError signal: 'bytes, as the answer of the method encode of a string, are not supported'
]

{ #category : 'methods - padding' }
JinjaStringType >> expandTabs: aValue to: aSize in: aRun [

	<jinjaMethod: 'expandtabs' arguments: #( #( tabsize 8 ) )>
	| string size |
	string := self stringOf: aValue.
	size := aRun integer: aSize.
	aRun checkSize: string size + ((string occurrencesOf: Character tab) * (size max: 0)).
	^ self result: (JinjaText expandTabs: string to: size)
]

{ #category : 'values' }
JinjaStringType >> fillArgument: aValue in: aRun [

	| text |
	text := self argument: aValue orFail: 'The fill character must be a unicode character, not {1}' in: aRun.
	text size = 1 ifFalse: [ JinjaTypeError signal: 'The fill character must be exactly one character long' ].
	^ text first
]

{ #category : 'values' }
JinjaStringType >> floatFrom: aValue in: aRun [

	| text |
	text := self stringOf: aValue.
	^ (JinjaNumberText floatIn: text) ifNil: [
		  JinjaValueError signal: 'could not convert string to float: ' , (JinjaText quote: text) ]
]

{ #category : 'methods - case' }
JinjaStringType >> fold: aValue in: aRun [

	<jinjaMethod: 'casefold' arguments: #(  )>
	^ self result: (JinjaUnicode fold: (self stringOf: aValue))
]

{ #category : 'methods - formatting' }
JinjaStringType >> format: aValue map: aDictionary in: aRun [

	<jinjaMethod: 'format_map' arguments: #( mapping #/ )>
	^ self
		  format: aValue
		  with: #(  )
		  keywords: aDictionary
		  in: aRun
]

{ #category : 'methods - formatting' }
JinjaStringType >> format: aValue with: arguments keywords: keywords in: aRun [

	<jinjaMethod: 'format' arguments: #( '*args' '**kwargs' )>
	^ self result: ((JinjaBraceFormat in: aRun)
			   isEscaping: self isMarkup;
			   arguments: arguments keywords: keywords;
			   format: (self stringOf: aValue))
]

{ #category : 'methods - searching' }
JinjaStringType >> found: anInteger [

	^ anInteger = -1
		  ifTrue: [ JinjaValueError signal: 'substring not found' ]
		  ifFalse: [ anInteger ]
]

{ #category : 'methods - changing' }
JinjaStringType >> from: aValue removePrefix: aPart in: aRun [

	<jinjaMethod: 'removeprefix' arguments: #( prefix #/ )>
	| string part |
	string := self stringOf: aValue.
	part := self string: aPart orFail: 'removeprefix() argument must be str, not {1}'.
	^ self result: ((JinjaText does: string have: part at: 1)
			   ifTrue: [ string allButFirst: part size ]
			   ifFalse: [ string ])
]

{ #category : 'methods - changing' }
JinjaStringType >> from: aValue removeSuffix: aPart in: aRun [

	<jinjaMethod: 'removesuffix' arguments: #( suffix #/ )>
	| string part |
	string := self stringOf: aValue.
	part := self string: aPart orFail: 'removesuffix() argument must be str, not {1}'.
	^ self result: ((part size <= string size and: [ JinjaText does: string have: part at: string size - part size + 1 ])
			   ifTrue: [ string allButLast: part size ]
			   ifFalse: [ string ])
]

{ #category : 'methods - searching' }
JinjaStringType >> in: aValue find: aPart from: start to: stop in: aRun [

	<jinjaMethod: 'find' arguments: #( sub #( start nil ) #( end nil ) #/ )>
	| part |
	part := self string: aPart orFailIn: 'find'.
	^ (self
		   in: aValue
		   from: start
		   to: stop
		   do: [ :string :first :last |
				   (JinjaText
					    indexOf: part
					    in: string
					    from: first
					    to: last) - 1 ]
		   run: aRun) ifNil: [ -1 ]
]

{ #category : 'methods - searching' }
JinjaStringType >> in: aValue findLast: aPart from: start to: stop in: aRun [

	<jinjaMethod: 'rfind' arguments: #( sub #( start nil ) #( end nil ) #/ )>
	| part |
	part := self string: aPart orFailIn: 'rfind'.
	^ (self
		   in: aValue
		   from: start
		   to: stop
		   do: [ :string :first :last |
				   (JinjaText
					    lastIndexOf: part
					    in: string
					    from: first
					    to: last) - 1 ]
		   run: aRun) ifNil: [ -1 ]
]

{ #category : 'methods - searching' }
JinjaStringType >> in: aValue from: start to: stop do: aBlock run: aRun [
	"Evaluate the block with the string and the first and last index, or answer nil when there is no such part."

	| string size first last |
	string := self stringOf: aValue.
	size := string size.
	first := start ifNil: [ 0 ] ifNotNil: [ self sliceBound: start ].
	last := stop ifNil: [ size ] ifNotNil: [ self sliceBound: stop ].
	first < 0 ifTrue: [ first := first + size max: 0 ].
	last := last < 0
		        ifTrue: [ last + size max: 0 ]
		        ifFalse: [ last min: size ].
	^ first > last ifFalse: [ aBlock value: string value: first + 1 value: last ]
]

{ #category : 'methods of Python' }
JinjaStringType >> in: aValue occurrencesOf: aPart from: start to: stop run: aRun [

	<jinjaMethod: 'count' arguments: #( sub #( start nil ) #( end nil ) #/ )>
	| part |
	part := self string: aPart orFailIn: 'count'.
	^ (self
		   in: aValue
		   from: start
		   to: stop
		   do: [ :string :first :last |
				   part isEmpty
					   ifTrue: [ last - first + 2 ]
					   ifFalse: [ (JinjaText indexesOf: part in: (string copyFrom: first to: last) limit: -1) size ] ]
		   run: aRun) ifNil: [ 0 ]
]

{ #category : 'methods - changing' }
JinjaStringType >> in: aValue replace: aPart with: aReplacement limit: aCount in: aRun [

	<jinjaMethod: 'replace' arguments: #( old new #/ #( count -1 ) )>
	| string old new indexes size next |
	string := self stringOf: aValue.
	old := self string: aPart orFailIn: 'replace'.
	new := self argument: aReplacement orFail: 'replace() argument 2 must be str, not {1}' in: aRun.
	indexes := JinjaText indexesOf: old in: string limit: (aRun integer: aCount).
	size := (new size - old size) * indexes size + string size.
	aRun checkSize: size.
	next := 1.
	^ self result: (String new: size streamContents: [ :stream |
				   indexes do: [ :index |
						   stream
							   nextPutAll: (string copyFrom: next to: index - 1);
							   nextPutAll: new.
						   next := index + old size ].
				   stream nextPutAll: (string copyFrom: next to: string size) ])
]

{ #category : 'methods - changing' }
JinjaStringType >> in: aValue tableFrom: aSource to: aTarget without: characters in: aRun [

	<jinjaMethod: 'maketrans' arguments: #( x #( y JinjaMissing ) #( z JinjaMissing ) #/ )>
	| table from to without |
	table := JinjaDict new.
	aTarget == #JinjaMissing ifTrue: [
			aSource jinjaType isMapping ifFalse: [ JinjaTypeError signal: 'if you give only one argument to maketrans it must be a dict' ].
			aSource keysAndValuesDo: [ :key :value |
					aRun tick.
					table at: (self codeOfKey: key asJinjaValue) put: value asJinjaValue ].
			^ table ].
	to := self string: aTarget orFail: 'maketrans() argument 2 must be str, not {1}'.
	without := characters == #JinjaMissing
		           ifTrue: [ '' ]
		           ifFalse: [ self string: characters orFail: 'maketrans() argument 3 must be str, not {1}' ].
	from := self string: aSource orFail: 'first maketrans argument must be a string if there is a second argument'.
	from size = to size ifFalse: [ JinjaValueError signal: 'the first two maketrans arguments must have equal length' ].
	from with: to do: [ :old :new |
			aRun tick.
			table at: old asInteger put: new asInteger ].
	without do: [ :each |
			aRun tick.
			table at: each asInteger put: nil ].
	^ table
]

{ #category : 'methods' }
JinjaStringType >> indexIn: aValue of: aPart from: start to: stop run: aRun [

	<jinjaMethod: 'index' arguments: #( sub #( start nil ) #( end nil ) #/ )>
	self string: aPart orFailIn: 'index'.
	^ self found: (self
			   in: aValue
			   find: aPart
			   from: start
			   to: stop
			   in: aRun)
]

{ #category : 'values' }
JinjaStringType >> integerFrom: aValue base: anInteger in: aRun [

	| text |
	text := self stringOf: aValue.
	^ (JinjaNumberText integerIn: text base: anInteger) ifNil: [
			  JinjaValueError signal: ('invalid literal for int() with base {1}: {2}' format: {
						   anInteger.
						   (JinjaText quote: text) }) ]
]

{ #category : 'values' }
JinjaStringType >> integerFrom: aValue in: aRun [

	^ self integerFrom: aValue base: 10 in: aRun
]

{ #category : 'methods - testing' }
JinjaStringType >> is: aValue all: aBlock [

	| string |
	string := self stringOf: aValue.
	^ string isNotEmpty and: [ string allSatisfy: aBlock ]
]

{ #category : 'comparing' }
JinjaStringType >> is: aValue atMost: anotherValue in: aRun [

	| type |
	type := anotherValue jinjaType.
	type isText ifFalse: [ ^ JinjaMissing ].
	^ (JinjaText is: (type stringOf: anotherValue) before: (self stringOf: aValue)) not
]

{ #category : 'methods - testing' }
JinjaStringType >> is: aValue cased: aBlock [
	"Answer whether the block is true for all characters that can be large or small, and whether there is one."

	| cased |
	cased := (self stringOf: aValue) select: [ :each | JinjaUnicode isCased: each ].
	^ cased isNotEmpty and: [ cased allSatisfy: aBlock ]
]

{ #category : 'comparing' }
JinjaStringType >> is: aValue lessThan: anotherValue in: aRun [

	| type |
	type := anotherValue jinjaType.
	type isText ifFalse: [ ^ JinjaMissing ].
	^ JinjaText is: (self stringOf: aValue) before: (type stringOf: anotherValue)
]

{ #category : 'methods - testing' }
JinjaStringType >> isAlphanumeric: aValue in: aRun [

	<jinjaMethod: 'isalnum' arguments: #(  )>
	^ self is: aValue all: [ :each | JinjaUnicode isAlphanumeric: each ]
]

{ #category : 'methods - testing' }
JinjaStringType >> isAscii: aValue in: aRun [

	<jinjaMethod: 'isascii' arguments: #(  )>
	^ (self stringOf: aValue) allSatisfy: [ :each | each asInteger < 128 ]
]

{ #category : 'methods - testing' }
JinjaStringType >> isDecimal: aValue in: aRun [

	<jinjaMethod: 'isdecimal' arguments: #(  )>
	^ self is: aValue all: [ :each | JinjaUnicode isDecimal: each ]
]

{ #category : 'methods - testing' }
JinjaStringType >> isDigits: aValue in: aRun [

	<jinjaMethod: 'isdigit' arguments: #(  )>
	^ self is: aValue all: [ :each | JinjaUnicode isDigit: each ]
]

{ #category : 'methods - testing' }
JinjaStringType >> isIdentifier: aValue in: aRun [

	<jinjaMethod: 'isidentifier' arguments: #(  )>
	^ JinjaText isIdentifier: (self stringOf: aValue)
]

{ #category : 'methods - testing' }
JinjaStringType >> isLetters: aValue in: aRun [

	<jinjaMethod: 'isalpha' arguments: #(  )>
	^ self is: aValue all: [ :each | JinjaUnicode isLetter: each ]
]

{ #category : 'methods - testing' }
JinjaStringType >> isLowercase: aValue in: aRun [

	<jinjaMethod: 'islower' arguments: #(  )>
	^ self is: aValue cased: [ :each | JinjaUnicode isLowercase: each ]
]

{ #category : 'methods - testing' }
JinjaStringType >> isNumeric: aValue in: aRun [

	<jinjaMethod: 'isnumeric' arguments: #(  )>
	^ self is: aValue all: [ :each | JinjaUnicode isNumeric: each ]
]

{ #category : 'methods - testing' }
JinjaStringType >> isPrintable: aValue in: aRun [

	<jinjaMethod: 'isprintable' arguments: #(  )>
	^ (self stringOf: aValue) allSatisfy: [ :each | JinjaUnicode isPrintable: each ]
]

{ #category : 'methods - testing' }
JinjaStringType >> isSpace: aValue in: aRun [

	<jinjaMethod: 'isspace' arguments: #(  )>
	^ self is: aValue all: [ :each | JinjaText isSpace: each ]
]

{ #category : 'testing' }
JinjaStringType >> isText [

	^ true
]

{ #category : 'methods - testing' }
JinjaStringType >> isTitlecase: aValue in: aRun [

	<jinjaMethod: 'istitle' arguments: #(  )>
	| isInside hasWord |
	isInside := hasWord := false.
	(self stringOf: aValue) do: [ :each |
			| isCased |
			isCased := JinjaUnicode isCased: each.
			(isCased and: [ (JinjaUnicode isLowercase: each) = isInside not ]) ifTrue: [ ^ false ].
			isCased ifTrue: [ hasWord := true ].
			isInside := isCased ].
	^ hasWord
]

{ #category : 'methods - testing' }
JinjaStringType >> isUppercase: aValue in: aRun [

	<jinjaMethod: 'isupper' arguments: #(  )>
	^ self is: aValue cased: [ :each | JinjaUnicode isUppercase: each ]
]

{ #category : 'methods - changing' }
JinjaStringType >> join: aValue with: elements in: aRun [

	<jinjaMethod: 'join' arguments: #( iterable #/ )>
	| separator parts |
	(elements jinjaType isIterable: elements) ifFalse: [ JinjaTypeError signal: 'can only join an iterable' ].
	separator := self stringOf: aValue.
	parts := OrderedCollection new.
	(aRun arrayFrom: elements) withIndexDo: [ :each :index |
			index > 1 ifTrue: [ parts addLast: separator ].
			parts addLast: (self part: each asJinjaValue at: index in: aRun) ].
	^ self result: (aRun join: parts)
]

{ #category : 'values' }
JinjaStringType >> keyOf: aValue [

	^ self stringOf: aValue
]

{ #category : 'methods - searching' }
JinjaStringType >> lastIndexIn: aValue of: aPart from: start to: stop run: aRun [

	<jinjaMethod: 'rindex' arguments: #( sub #( start nil ) #( end nil ) #/ )>
	self string: aPart orFailIn: 'rindex'.
	^ self found: (self
			   in: aValue
			   findLast: aPart
			   from: start
			   to: stop
			   in: aRun)
]

{ #category : 'methods - splitting' }
JinjaStringType >> linesOf: aValue withEnds: aBoolean in: aRun [

	<jinjaMethod: 'splitlines' arguments: #( #( keepends false ) )>
	^ self results: (JinjaText linesOf: (self stringOf: aValue) withEnds: (aRun isTrue: aBoolean))
]

{ #category : 'methods - case' }
JinjaStringType >> lowercase: aValue in: aRun [

	<jinjaMethod: 'lower' arguments: #(  )>
	^ self result: (JinjaUnicode lowercase: (self stringOf: aValue))
]

{ #category : 'operators' }
JinjaStringType >> modulo: aValue with: anotherValue in: aRun [

	^ self result: ((JinjaPercentFormat on: (self stringOf: aValue) in: aRun)
			   isEscaping: self isMarkup;
			   format: anotherValue)
]

{ #category : 'accessing' }
JinjaStringType >> name [

	^ 'str'
]

{ #category : 'methods - padding' }
JinjaStringType >> pad: aValue left: left right: right with: aCharacter in: aRun [

	| string size |
	string := self stringOf: aValue.
	size := string size + (left max: 0) + (right max: 0).
	aRun checkSize: size.
	^ self result: (String new: size streamContents: [ :stream |
				   stream
					   next: (left max: 0) put: aCharacter;
					   nextPutAll: string;
					   next: (right max: 0) put: aCharacter ])
]

{ #category : 'methods - padding' }
JinjaStringType >> padLeft: aValue to: aWidth with: aFill in: aRun [

	<jinjaMethod: 'rjust' arguments: #( width #( fillchar ' ' ) #/ )>
	^ self
		  pad: aValue
		  left: (aRun integer: aWidth) - (self stringOf: aValue) size
		  right: 0
		  with: (self fillArgument: aFill in: aRun)
		  in: aRun
]

{ #category : 'methods - padding' }
JinjaStringType >> padRight: aValue to: aWidth with: aFill in: aRun [

	<jinjaMethod: 'ljust' arguments: #( width #( fillchar ' ' ) #/ )>
	^ self
		  pad: aValue
		  left: 0
		  right: (aRun integer: aWidth) - (self stringOf: aValue) size
		  with: (self fillArgument: aFill in: aRun)
		  in: aRun
]

{ #category : 'methods - changing' }
JinjaStringType >> part: aValue at: anIndex in: aRun [
	"Answer the text of an element to join."

	| type |
	type := aValue jinjaType.
	^ type isText
		  ifTrue: [ type stringOf: aValue ]
		  ifFalse: [
				  JinjaTypeError signal: ('sequence item {1}: expected str instance, {2} found' format: {
							   (anIndex - 1).
							   (type nameOf: aValue) }) ]
]

{ #category : 'methods - searching' }
JinjaStringType >> partFrom: aValue for: aString [

	| type |
	type := aValue jinjaType.
	type isText ifFalse: [
			JinjaTypeError signal: ('tuple for {1} must only contain str, not {2}' format: {
						 aString.
						 (type nameOf: aValue) }) ].
	^ type stringOf: aValue
]

{ #category : 'methods - splitting' }
JinjaStringType >> partition: aValue at: aSeparator in: aRun [

	<jinjaMethod: 'partition' arguments: #( sep #/ )>
	| string separator index |
	string := self stringOf: aValue.
	separator := self separator: aSeparator orFail: 'must be str, not {1}'.
	index := JinjaText
		         indexOf: separator
		         in: string
		         from: 1
		         to: string size.
	^ index = 0
		  ifTrue: [ self partsOf: aValue at: string size + 1 with: '' ]
		  ifFalse: [ self partsOf: aValue at: index with: aSeparator ]
]

{ #category : 'methods - splitting' }
JinjaStringType >> partitionBack: aValue at: aSeparator in: aRun [

	<jinjaMethod: 'rpartition' arguments: #( sep #/ )>
	| string separator index |
	string := self stringOf: aValue.
	separator := self separator: aSeparator orFail: 'must be str, not {1}'.
	index := JinjaText
		         lastIndexOf: separator
		         in: string
		         from: 1
		         to: string size.
	^ index = 0
		  ifTrue: [ self partsOf: aValue at: 1 with: '' ]
		  ifFalse: [ self partsOf: aValue at: index with: aSeparator ]
]

{ #category : 'methods - searching' }
JinjaStringType >> partsFrom: aValue for: aString in: aRun [
	"Answer the values of an argument that is a string, or a tuple of several. Python looks at the elements of a tuple one after the other, and does not see a wrong one after one that fits."

	| type |
	type := aValue jinjaType.
	type isText ifTrue: [ ^ { aValue } ].
	type isTuple ifTrue: [ ^ aValue ].
	JinjaTypeError signal: ('{1} first arg must be str or a tuple of str, not {2}' format: {
				 aString.
				 (type nameOf: aValue) })
]

{ #category : 'methods - splitting' }
JinjaStringType >> partsOf: aValue at: anIndex with: aSeparator [
	"The part in the middle is the separator itself, so it stays safe for HTML when it was."

	| string type separator |
	string := self stringOf: aValue.
	type := aSeparator jinjaType.
	separator := type stringOf: aSeparator.
	^ JinjaTuple
		  with: (self result: (string first: anIndex - 1))
		  with: (type isMarkup
				   ifTrue: [ aSeparator ]
				   ifFalse: [ self result: separator ])
		  with: (self result: (string allButFirst: anIndex + separator size - 1))
]

{ #category : 'values' }
JinjaStringType >> print: aValue on: aStream in: aRun [

	JinjaText quote: (self stringOf: aValue) on: aStream
]

{ #category : 'operators' }
JinjaStringType >> repeat: aValue times: anInteger [

	| string |
	string := self stringOf: aValue.
	^ self result:
		  (String new: string size * anInteger streamContents: [ :stream | anInteger timesRepeat: [ stream nextPutAll: string ] ])
]

{ #category : 'values' }
JinjaStringType >> result: aString [
	"Answer the value for the text that a method of mine has made."

	^ aString
]

{ #category : 'values' }
JinjaStringType >> results: strings [

	^ JinjaList withAll: (strings collect: [ :each | self result: each ])
]

{ #category : 'values' }
JinjaStringType >> separator: aValue orFail: aString [

	| text |
	text := self string: aValue orFail: aString.
	text ifEmpty: [ JinjaValueError signal: 'empty separator' ].
	^ text
]

{ #category : 'methods - splitting' }
JinjaStringType >> split: aValue by: aSeparator limit: aCount in: aRun [

	<jinjaMethod: 'split' arguments: #( #( sep nil ) #( maxsplit -1 ) )>
	| limit |
	limit := aRun integer: aCount.
	^ self results: (JinjaText split: (self stringOf: aValue) by: (aSeparator ifNotNil: [ self separator: aSeparator orFail: 'must be str or None, not {1}' ]) limit: limit)
]

{ #category : 'methods - splitting' }
JinjaStringType >> splitBack: aValue by: aSeparator limit: aCount in: aRun [

	<jinjaMethod: 'rsplit' arguments: #( #( sep nil ) #( maxsplit -1 ) )>
	| limit |
	limit := aRun integer: aCount.
	^ self results: (JinjaText splitBack: (self stringOf: aValue) by: (aSeparator ifNotNil: [ self separator: aSeparator orFail: 'must be str or None, not {1}' ]) limit: limit)
]

{ #category : 'values' }
JinjaStringType >> string: aValue orFail: aString [
	"Answer the string of an argument. The text of the error has {1} for the type that the argument has."

	| type |
	type := aValue jinjaType.
	type isText ifFalse: [ JinjaTypeError signal: (aString format: { (type nameOf: aValue) }) ].
	^ type stringOf: aValue
]

{ #category : 'values' }
JinjaStringType >> string: aValue orFailIn: aName [
	"The same, for the first argument of a method that has several."

	^ self string: aValue orFail: aName , '() argument 1 must be str, not {1}'
]

{ #category : 'values' }
JinjaStringType >> stringOf: aValue [
	"Answer a string of Pharo. The value may be a symbol."

	^ aValue asString
]

{ #category : 'methods - changing' }
JinjaStringType >> strip: aValue of: characters in: aRun [

	<jinjaMethod: 'strip' arguments: #( #( chars nil ) #/ )>
	^ self
		  strip: aValue
		  of: characters
		  left: true
		  right: true
		  in: aRun
]

{ #category : 'methods - changing' }
JinjaStringType >> strip: aValue of: characters left: isLeft right: isRight in: aRun [

	| name |
	name := isRight ifFalse: [ 'lstrip' ] ifTrue: [ isLeft ifTrue: [ 'strip' ] ifFalse: [ 'rstrip' ] ].
	^ self result: (JinjaText
			   strip: (self stringOf: aValue)
			   of: (characters ifNotNil: [ self string: characters orFail: name , ' arg must be None or str' ])
			   left: isLeft
			   right: isRight)
]

{ #category : 'methods - changing' }
JinjaStringType >> stripLeft: aValue of: characters in: aRun [

	<jinjaMethod: 'lstrip' arguments: #( #( chars nil ) #/ )>
	^ self
		  strip: aValue
		  of: characters
		  left: true
		  right: false
		  in: aRun
]

{ #category : 'methods - changing' }
JinjaStringType >> stripRight: aValue of: characters in: aRun [

	<jinjaMethod: 'rstrip' arguments: #( #( chars nil ) #/ )>
	^ self
		  strip: aValue
		  of: characters
		  left: false
		  right: true
		  in: aRun
]

{ #category : 'methods - case' }
JinjaStringType >> swapCase: aValue in: aRun [

	<jinjaMethod: 'swapcase' arguments: #(  )>
	^ self result: (JinjaUnicode swapCase: (self stringOf: aValue))
]

{ #category : 'values' }
JinjaStringType >> textOf: aValue in: aRun [

	^ self stringOf: aValue
]

{ #category : 'methods - case' }
JinjaStringType >> titlecase: aValue in: aRun [

	<jinjaMethod: 'title' arguments: #(  )>
	^ self result: (JinjaUnicode titlecase: (self stringOf: aValue))
]

{ #category : 'methods - changing' }
JinjaStringType >> translate: aValue with: aTable in: aRun [

	<jinjaMethod: 'translate' arguments: #( table #/ )>
	| type string |
	type := aTable jinjaType.
	string := self stringOf: aValue.
	(string isEmpty or: [ type isText or: [ type isIndexed: aTable ] ]) ifFalse: [
		self fail: '{1} object is not subscriptable' with: (type nameOf: aTable) ].
	^ self result: (String streamContents: [ :stream |
				   string do: [ :each |
						   | found |
						   aRun tick.
						   aRun checkPositionOf: stream.
						   found := type at: each asInteger of: aTable in: aRun.
						   found == JinjaMissing
							   ifTrue: [ stream nextPut: each ]
							   ifFalse: [ found ifNotNil: [ stream nextPutAll: (self translation: found in: aRun) ] ] ] ])
]

{ #category : 'methods - changing' }
JinjaStringType >> translation: aValue in: aRun [

	| type |
	type := aValue jinjaType.
	type isText ifTrue: [ ^ type stringOf: aValue ].
	type isIntegral ifFalse: [ JinjaTypeError signal: 'character mapping must return integer, None or str' ].
	^ ((type numberFrom: aValue) between: 0 and: 16r10FFFF)
		  ifTrue: [ (Character value: (type numberFrom: aValue)) asString ]
		  ifFalse: [ JinjaValueError signal: 'character mapping must be in range(0x110000)' ]
]

{ #category : 'methods - case' }
JinjaStringType >> uppercase: aValue in: aRun [

	<jinjaMethod: 'upper' arguments: #(  )>
	^ self result: (JinjaUnicode uppercase: (self stringOf: aValue))
]

{ #category : 'methods - padding' }
JinjaStringType >> zeroFill: aValue to: aWidth in: aRun [

	<jinjaMethod: 'zfill' arguments: #( width #/ )>
	| string missing sign |
	string := self stringOf: aValue.
	missing := (aRun integer: aWidth) - string size max: 0.
	aRun checkSize: string size + missing.
	sign := (string isNotEmpty and: [ '+-' includes: string first ])
		        ifTrue: [ 1 ]
		        ifFalse: [ 0 ].
	^ self result: (string first: sign) , (String new: missing withAll: $0) , (string allButFirst: sign)
]
