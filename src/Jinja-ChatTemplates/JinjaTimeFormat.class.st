"
I write a date and a time as `strftime` of Python does, with English names. The pragma of a method says for which directive it is.

```smalltalk
JinjaTimeFormat format: '%A, %-d %B %Y, %H:%M' at: (DateAndTime year: 2026 month: 1 day: 3 hour: 9 minute: 5 second: 0)
	""'Saturday, 3 January 2026, 09:05'""
```

A directive that I do not know is an error, because C libraries do not agree on what it gives.
"
Class {
	#name : 'JinjaTimeFormat',
	#superclass : 'Object',
	#instVars : [
		'moment',
		'stream'
	],
	#category : 'Jinja-ChatTemplates-Language',
	#package : 'Jinja-ChatTemplates',
	#tag : 'Language'
}

{ #category : 'formatting' }
JinjaTimeFormat class >> format: aString at: aDateAndTime [

	^ self new format: aString at: aDateAndTime
]

{ #category : 'years' }
JinjaTimeFormat >> century [

	<directive: $C width: 2 fill: '0'>
	^ moment year // 100
]

{ #category : 'combinations' }
JinjaTimeFormat >> dateAndTime [

	<directive: $c>
	^ self textOf: '%a %b %e %H:%M:%S %Y'
]

{ #category : 'days' }
JinjaTimeFormat >> day [

	<directive: $d width: 2 fill: '0'>
	<directive: $e width: 2 fill: ' '>
	^ moment dayOfMonth
]

{ #category : 'days' }
JinjaTimeFormat >> dayFromMonday [
	"Monday is 1, Sunday is 7."

	<directive: $u width: 1 fill: '0'>
	^ moment dayOfWeek - 2 \\ 7 + 1
]

{ #category : 'days' }
JinjaTimeFormat >> dayName [

	<directive: $A>
	^ moment dayOfWeekName
]

{ #category : 'days' }
JinjaTimeFormat >> dayOfYear [

	<directive: $j width: 3 fill: '0'>
	^ moment dayOfYear
]

{ #category : 'days' }
JinjaTimeFormat >> daysSinceSunday [

	<directive: $w width: 1 fill: '0'>
	^ moment dayOfWeek - 1
]

{ #category : 'formatting' }
JinjaTimeFormat >> format: aString at: aDateAndTime [

	moment := aDateAndTime.
	^ String streamContents: [ :aStream |
			  stream := aStream.
			  self write: aString ]
]

{ #category : 'times' }
JinjaTimeFormat >> halfOfDay [

	<directive: $p>
	^ moment hour24 < 12
		  ifTrue: [ 'AM' ]
		  ifFalse: [ 'PM' ]
]

{ #category : 'times' }
JinjaTimeFormat >> hour [

	<directive: $H width: 2 fill: '0'>
	<directive: $k width: 2 fill: ' '>
	^ moment hour24
]

{ #category : 'combinations' }
JinjaTimeFormat >> hourAndMinute [

	<directive: $R>
	^ self textOf: '%H:%M'
]

{ #category : 'times' }
JinjaTimeFormat >> hourOfHalf [

	<directive: $I width: 2 fill: '0'>
	<directive: $l width: 2 fill: ' '>
	^ moment hour12
]

{ #category : 'combinations' }
JinjaTimeFormat >> isoDate [

	<directive: $F>
	^ self textOf: '%Y-%m-%d'
]

{ #category : 'combinations' }
JinjaTimeFormat >> lineEnd [

	<directive: $n>
	^ String lf
]

{ #category : 'times' }
JinjaTimeFormat >> microseconds [

	<directive: $f>
	^ moment nanoSecond // 1000 printStringPadded: 6
]

{ #category : 'times' }
JinjaTimeFormat >> minute [

	<directive: $M width: 2 fill: '0'>
	^ moment minute
]

{ #category : 'months' }
JinjaTimeFormat >> month [

	<directive: $m width: 2 fill: '0'>
	^ moment month
]

{ #category : 'months' }
JinjaTimeFormat >> monthName [

	<directive: $B>
	^ moment monthName
]

{ #category : 'combinations' }
JinjaTimeFormat >> percent [

	<directive: $%>
	^ '%'
]

{ #category : 'private' }
JinjaTimeFormat >> pragmaFor: aCharacterOrNil isShort: isShort [
	"Answer the pragma of the method that knows this directive."

	self class methods do: [ :method |
			method pragmas do: [ :pragma |
					pragma arguments first = aCharacterOrNil ifTrue: [
						(isShort not or: [ pragma selector = #directive:width:fill: ]) ifTrue: [ ^ pragma ] ] ] ].
	^ JinjaUnsupportedError signal: ('the directive {1}{2} of strftime is not supported' format: {
				   (isShort
					    ifTrue: [ '%-' ]
					    ifFalse: [ '%' ]).
				   (aCharacterOrNil ifNil: [ '' ]) })
]

{ #category : 'times' }
JinjaTimeFormat >> second [

	<directive: $S width: 2 fill: '0'>
	^ moment second
]

{ #category : 'times' }
JinjaTimeFormat >> secondsSinceUnixEpoch [

	<directive: $s width: 1 fill: '0'>
	^ moment asUnixTime
]

{ #category : 'combinations' }
JinjaTimeFormat >> shortDate [

	<directive: $D>
	<directive: $x>
	^ self textOf: '%m/%d/%y'
]

{ #category : 'days' }
JinjaTimeFormat >> shortDayName [

	<directive: $a>
	^ self dayName first: 3
]

{ #category : 'months' }
JinjaTimeFormat >> shortMonthName [

	<directive: $b>
	<directive: $h>
	^ self monthName first: 3
]

{ #category : 'weeks' }
JinjaTimeFormat >> shortYearOfWeek [

	<directive: $g width: 2 fill: '0'>
	^ self yearOfWeek \\ 100
]

{ #category : 'combinations' }
JinjaTimeFormat >> tab [

	<directive: $t>
	^ String tab
]

{ #category : 'private' }
JinjaTimeFormat >> textOf: aFormat [

	^ self class format: aFormat at: moment
]

{ #category : 'weeks' }
JinjaTimeFormat >> thursday [
	"Answer the Thursday of the week, which starts on Monday."

	^ moment asDate addDays: 4 - self dayFromMonday
]

{ #category : 'combinations' }
JinjaTimeFormat >> time [

	<directive: $T>
	<directive: $X>
	^ self textOf: '%H:%M:%S'
]

{ #category : 'combinations' }
JinjaTimeFormat >> timeOfHalf [

	<directive: $r>
	^ self textOf: '%I:%M:%S %p'
]

{ #category : 'weeks' }
JinjaTimeFormat >> week [
	"The first week of a year in ISO 8601 is the one with its first Thursday."

	<directive: $V width: 2 fill: '0'>
	^ self thursday dayOfYear - 1 // 7 + 1
]

{ #category : 'weeks' }
JinjaTimeFormat >> weekFromMonday [
	"The first Monday of the year starts week 1."

	<directive: $W width: 2 fill: '0'>
	^ moment dayOfYear + 7 - self dayFromMonday // 7
]

{ #category : 'weeks' }
JinjaTimeFormat >> weekFromSunday [
	"The first Sunday of the year starts week 1."

	<directive: $U width: 2 fill: '0'>
	^ moment dayOfYear + 6 - self daysSinceSunday // 7
]

{ #category : 'private' }
JinjaTimeFormat >> write: aString [

	| source |
	source := aString readStream.
	[ source atEnd ] whileFalse: [
			| character |
			character := source next.
			character = $%
				ifTrue: [ self writeDirectiveFrom: source ]
				ifFalse: [ stream nextPut: character ] ]
]

{ #category : 'private' }
JinjaTimeFormat >> writeDirectiveFrom: aStream [
	"A minus sign asks for a number without the zeros or the spaces before it."

	| isShort pragma |
	isShort := aStream peekFor: $-.
	pragma := self pragmaFor: aStream next isShort: isShort.
	pragma selector = #directive: ifTrue: [ ^ stream nextPutAll: (self perform: pragma methodSelector) ].
	stream nextPutAll: ((self perform: pragma methodSelector) printString
			 padLeftTo: (isShort
					  ifTrue: [ 1 ]
					  ifFalse: [ pragma arguments second ])
			 with: pragma arguments third first)
]

{ #category : 'years' }
JinjaTimeFormat >> year [

	<directive: $Y width: 1 fill: '0'>
	^ moment year
]

{ #category : 'years' }
JinjaTimeFormat >> yearOfCentury [

	<directive: $y width: 2 fill: '0'>
	^ moment year \\ 100
]

{ #category : 'weeks' }
JinjaTimeFormat >> yearOfWeek [

	<directive: $G width: 1 fill: '0'>
	^ self thursday year
]

{ #category : 'times' }
JinjaTimeFormat >> zone [
	"The time that Python gives here knows no time zone, and writes nothing."

	<directive: $z>
	<directive: $Z>
	^ ''
]
