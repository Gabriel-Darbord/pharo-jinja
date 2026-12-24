"
I make links of the web and mail addresses in a text. I follow `jinja2.utils.urlize`, whose regular expressions I read by hand, so that a long text can not make me slow.

```smalltalk
(JinjaTemplate fromString: '{{ ""See pharo.org."" | urlize }}') render.
	""'See <a href=""""https://pharo.org"""" rel=""""noopener"""">pharo.org</a>.'""
```
"
Class {
	#name : 'JinjaUrlizer',
	#superclass : 'Object',
	#instVars : [
		'limit',
		'attributes',
		'extraSchemes',
		'run'
	],
	#category : 'Jinja-Filters',
	#package : 'Jinja',
	#tag : 'Filters'
}

{ #category : 'instance creation' }
JinjaUrlizer class >> in: aRun [

	^ self new setRun: aRun
]

{ #category : 'instance creation' }
JinjaUrlizer class >> topLevelDomains [
	"Answer the ones that make a link of a name without `https://` or `www.` before it."

	^ #( 'com' 'net' 'int' 'edu' 'gov' 'org' 'info' 'mil' )
]

{ #category : 'private' }
JinjaUrlizer >> closingSizeIn: aTail for: aString opening: opening closing: closing [
	"Answer how much of the tail belongs to the address, because a bracket was opened inside of it."

	| count indexes |
	count := (JinjaText indexesOf: opening in: aString limit: -1) size.
	count <= (JinjaText indexesOf: closing in: aString limit: -1) size ifTrue: [ ^ 0 ].
	indexes := JinjaText indexesOf: closing in: aTail limit: count.
	^ indexes ifEmpty: [ 0 ] ifNotEmpty: [ indexes last + closing size - 1 ]
]

{ #category : 'accessing' }
JinjaUrlizer >> extraSchemes: aValue [
	"Take the beginnings, such as `ftp://`, of other addresses that become links."

	(aValue isNil or: [ (run isTrue: aValue) not ]) ifTrue: [ ^ self ].
	extraSchemes := (run arrayFrom: aValue) collect: [ :each | self schemeFrom: each ]
]

{ #category : 'private' }
JinjaUrlizer >> headOf: aString [
	"Answer the opening brackets before the address."

	| index size |
	index := 1.
	[
		size := #( '(' '<' '&lt;' )
			        detect: [ :each | JinjaText does: aString have: each at: index ]
			        ifFound: [ :each | each size ]
			        ifNone: [ 0 ].
		size > 0 ] whileTrue: [ index := index + size ].
	^ aString first: index - 1
]

{ #category : 'private' }
JinjaUrlizer >> hostIn: aString [

	^ aString first: (aString findFirst: [ :each | ':/?#' includes: each ]) - 1 \\ (aString size + 1)
]

{ #category : 'testing' }
JinjaUrlizer >> is: aString digitsUpTo: aSize [

	^ (aString size between: 1 and: aSize) and: [ aString allSatisfy: [ :each | JinjaUnicode isDecimal: each ] ]
]

{ #category : 'testing' }
JinjaUrlizer >> is: aString hostWithScheme: aScheme [

	| host labels |
	host := self hostIn: aString.
	(self isPathAfterHost: (aString allButFirst: host size)) ifFalse: [ ^ false ].
	labels := $. split: host.
	^ ((self isTopLevelDomain: labels last) and: [ labels allButLast allSatisfy: [ :each | self isLabel: each ] ]) or: [
		  (aScheme beginsWith: 'http') and: [ labels size = 4 and: [ labels allSatisfy: [ :each | self is: each digitsUpTo: 3 ] ] ] ]
]

{ #category : 'testing' }
JinjaUrlizer >> isKnownHost: aString [

	| host labels |
	host := self hostIn: aString.
	(self isPathAfterHost: (aString allButFirst: host size)) ifFalse: [ ^ false ].
	labels := $. split: host.
	^ labels size > 1 and: [
			  (self class topLevelDomains includes: labels last asLowercase) and: [
				  labels allButLast allSatisfy: [ :each | (each size between: 2 and: 63) and: [ self isLabel: each ] ] ] ]
]

{ #category : 'testing' }
JinjaUrlizer >> isLabel: aString [

	^ aString isNotEmpty and: [ aString allSatisfy: [ :each | (JinjaText isWord: each) or: [ '%-' includes: each ] ] ]
]

{ #category : 'testing' }
JinjaUrlizer >> isMailAddress: aString [

	| at domain dot |
	at := aString lastIndexOf: $@.
	at > 1 ifFalse: [ ^ false ].
	domain := aString allButFirst: at.
	dot := domain lastIndexOf: $..
	^ dot > 1 and: [
			  dot < domain size and: [
					  (JinjaText isWord: domain first) and: [
							  (domain allSatisfy: [ :each | (JinjaText isWord: each) or: [ '.-' includes: each ] ]) and: [
								  (domain allButFirst: dot) allSatisfy: [ :each | JinjaText isWord: each ] ] ] ] ]
]

{ #category : 'testing' }
JinjaUrlizer >> isNumberedHost: aString [
	"Answer whether the string looks like an address of version 6 of the internet protocol."

	| parts count |
	parts := $: split: aString.
	(parts size >= 3 and: [ (parts first: 2) allSatisfy: [ :each | each size <= 4 ] ]) ifFalse: [ ^ false ].
	(parts allSatisfy: [ :part |
		 part allSatisfy: [ :each | (JinjaUnicode isDecimal: each) or: [ each asLowercase between: $a and: $f ] ] ]) ifFalse: [ ^ false ].
	count := 0.
	(parts allButFirst: 2) allButLast do: [ :each | count := count + (each size + 3 // 4 max: 1) ].
	^ count + (parts last size + 3 // 4) <= 6
]

{ #category : 'testing' }
JinjaUrlizer >> isPathAfterHost: aString [
	"Answer whether there is a port, then a path, a query or a fragment, or nothing at all."

	| rest digits |
	rest := aString.
	(rest beginsWith: ':') ifTrue: [
			digits := self hostIn: rest allButFirst.
			(self is: digits digitsUpTo: 5) ifFalse: [ ^ false ].
			rest := rest allButFirst: digits size + 1 ].
	^ rest isEmpty or: [ '/?#' includes: rest first ]
]

{ #category : 'testing' }
JinjaUrlizer >> isTopLevelDomain: aString [

	((aString size between: 2 and: 63) and: [
		 aString allSatisfy: [ :each | (each asLowercase between: $a and: $z) or: [ #( 16r17F 16r212A ) includes: each asInteger ] ] ])
		ifTrue: [ ^ true ].
	^ (aString asLowercase beginsWith: 'xn--') and: [
			  (aString size - 4 between: 2 and: 59) and: [
				  (aString allButFirst: 4) allSatisfy: [ :each | (JinjaText isWord: each) or: [ each = $% ] ] ] ]
]

{ #category : 'testing' }
JinjaUrlizer >> isWebAddress: aString [

	| scheme rest |
	scheme := #( 'https://' 'http://' 'www.' ) detect: [ :each | aString asLowercase beginsWith: each ] ifNone: [ '' ].
	rest := aString allButFirst: scheme size.
	((scheme beginsWith: 'http') and: [ rest beginsWith: '[' ]) ifTrue: [
			| end |
			end := rest indexOf: $].
			^ end > 0 and: [ (self isNumberedHost: (rest copyFrom: 2 to: end - 1)) and: [ self isPathAfterHost: (rest allButFirst: end) ] ] ].
	^ (scheme isNotEmpty and: [ self is: rest hostWithScheme: scheme ]) or: [ self isKnownHost: aString ]
]

{ #category : 'accessing' }
JinjaUrlizer >> limit: aValue [
	"The text of a link has at most so many characters. Nil is no limit. Another value than a number fails at the first link, as in Python."

	limit := aValue
]

{ #category : 'accessing' }
JinjaUrlizer >> rel: aString target: aValue [

	attributes := String streamContents: [ :stream |
			              self write: 'rel' value: aString on: stream.
			              self write: 'target' value: aValue on: stream ]
]

{ #category : 'private' }
JinjaUrlizer >> schemeFrom: aValue [

	| type text name |
	type := aValue jinjaType.
	type isText ifFalse: [
		JinjaTypeError signal: 'expected string or bytes-like object, got ' , (JinjaText quote: (type nameOf: aValue)) ].
	text := run textOf: aValue.
	name := text copyUpTo: $:.
	(name size >= 2 and: [
			 (name allSatisfy: [ :each | (JinjaText isWord: each) or: [ '.+-' includes: each ] ]) and: [
				 #( ':' ':/' '://' ) includes: (text allButFirst: name size) ] ]) ifFalse: [
		JinjaFilterArgumentError signal: (run printOf: aValue) , ' is not a valid URI scheme prefix.' ].
	^ text
]

{ #category : 'initialization' }
JinjaUrlizer >> setRun: aRun [

	run := aRun.
	attributes := ''.
	extraSchemes := #(  )
]

{ #category : 'private' }
JinjaUrlizer >> shorten: aString [

	(limit isNil or: [ (run is: aString size related: #> to: limit) not ]) ifTrue: [ ^ aString ].
	^ (run
		   slice: aString
		   from: nil
		   to: limit
		   by: nil) , '...'
]

{ #category : 'private' }
JinjaUrlizer >> tailOf: aString [
	"Answer the closing brackets and the marks after the address."

	| end size |
	end := aString size.
	[
		size := #( ')' '>' '.' ',' '&gt;' )
			        detect: [ :each | end >= each size and: [ JinjaText does: aString have: each at: end - each size + 1 ] ]
			        ifFound: [ :each | each size ]
			        ifNone: [ 0 ].
		size > 0 ] whileTrue: [ end := end - size ].
	^ aString allButFirst: end
]

{ #category : 'writing' }
JinjaUrlizer >> textOf: aString [
	"Answer the HTML with links. The string is escaped already."

	| result |
	result := String new: aString size streamContents: [ :stream |
			          | start end |
			          start := 1.
			          [ start <= aString size ] whileTrue: [
					          end := start.
					          [ end <= aString size and: [ (JinjaText isSpace: (aString at: end)) not ] ] whileTrue: [ end := end + 1 ].
					          end > start ifTrue: [ self writeWord: (aString copyFrom: start to: end - 1) on: stream ].
					          end <= aString size ifTrue: [ stream nextPut: (aString at: end) ].
					          run tick.
					          start := end + 1 ] ].
	run checkSize: result size.
	^ result
]

{ #category : 'private' }
JinjaUrlizer >> write: aString value: aValue on: aStream [

	(aValue isNotNil and: [ run isTrue: aValue ]) ifFalse: [ ^ self ].
	aStream
		space;
		nextPutAll: aString;
		nextPutAll: '="';
		nextPutAll: (run escapedTextOf: aValue);
		nextPut: $"
]

{ #category : 'writing' }
JinjaUrlizer >> writeAddress: aString on: aStream [

	(self isWebAddress: aString) ifTrue: [
			| address |
			address := ((aString beginsWith: 'https://') or: [ aString beginsWith: 'http://' ])
				           ifTrue: [ aString ]
				           ifFalse: [ 'https://' , aString ].
			^ self
				  writeLinkTo: address
				  with: attributes
				  text: (self shorten: aString)
				  on: aStream ].
	((aString beginsWith: 'mailto:') and: [ self isMailAddress: (aString allButFirst: 7) ]) ifTrue: [
			^ self
				  writeLinkTo: aString
				  with: ''
				  text: (aString allButFirst: 7)
				  on: aStream ].
	((aString includes: $@) and: [
		 (aString beginsWith: 'www.') not and: [ (aString includes: $:) not and: [ self isMailAddress: aString ] ] ]) ifTrue: [
			^ self
				  writeLinkTo: 'mailto:' , aString
				  with: ''
				  text: aString
				  on: aStream ].
	(extraSchemes anySatisfy: [ :each | aString ~= each and: [ aString beginsWith: each ] ]) ifTrue: [
			^ self
				  writeLinkTo: aString
				  with: attributes
				  text: aString
				  on: aStream ].
	aStream nextPutAll: aString
]

{ #category : 'writing' }
JinjaUrlizer >> writeLinkTo: anAddress with: someAttributes text: aString on: aStream [

	aStream
		nextPutAll: '<a href="';
		nextPutAll: anAddress;
		nextPut: $";
		nextPutAll: someAttributes;
		nextPut: $>;
		nextPutAll: aString;
		nextPutAll: '</a>'
]

{ #category : 'writing' }
JinjaUrlizer >> writeWord: aString on: aStream [

	| head tail middle |
	head := self headOf: aString.
	middle := aString allButFirst: head size.
	tail := self tailOf: middle.
	middle := middle allButLast: tail size.
	#( '()' '(' ')' '<>' '<' '>' 'lt' '&lt;' '&gt;' ) groupsOf: 3 atATimeDo: [ :name :opening :closing |
			| size |
			size := self
				        closingSizeIn: tail
				        for: middle
				        opening: opening
				        closing: closing.
			middle := middle , (tail first: size).
			tail := tail allButFirst: size ].
	aStream nextPutAll: head.
	self writeAddress: middle on: aStream.
	aStream nextPutAll: tail
]
