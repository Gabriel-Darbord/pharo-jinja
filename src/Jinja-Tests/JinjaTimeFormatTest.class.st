"
I test how dates are written. The texts come from `strftime` of Python.
"
Class {
	#name : 'JinjaTimeFormatTest',
	#superclass : 'TestCase',
	#category : 'Jinja-Tests-Chat',
	#package : 'Jinja-Tests',
	#tag : 'Chat'
}

{ #category : 'private' }
JinjaTimeFormatTest >> assert: aFormat gives: aString [

	self
		assert: (JinjaTimeFormat format: aFormat at: (DateAndTime
					  year: 2026
					  month: 1
					  day: 3
					  hour: 0
					  minute: 7
					  second: 9
					  nanoSecond: 1234567
					  offset: 0 hours))
		equals: aString
]

{ #category : 'tests' }
JinjaTimeFormatTest >> testDates [

	self assert: '%a %A %w %u %d %e %j' gives: 'Sat Saturday 6 6 03  3 003'.
	self assert: '%b %h %B %m %y %Y %C' gives: 'Jan Jan January 01 26 2026 20'.
	self assert: '%F %D %x' gives: '2026-01-03 01/03/26 01/03/26'
]

{ #category : 'tests' }
JinjaTimeFormatTest >> testTimes [

	self assert: '%H %k %I %l %M %S %f %p' gives: '00  0 12 12 07 09 001234 AM'.
	self assert: '%T %X %R %r' gives: '00:07:09 00:07:09 00:07 12:07:09 AM'.
	self assert: '%c' gives: 'Sat Jan  3 00:07:09 2026'.
	self assert: '[%z%Z] %%' gives: '[] %'
]

{ #category : 'tests' }
JinjaTimeFormatTest >> testUnknownDirectives [

	#( '%Q' '%' '%-a' '%-' '%E' ) do: [ :each | self should: [ self assert: each gives: '' ] raise: JinjaUnsupportedError ]
]

{ #category : 'tests' }
JinjaTimeFormatTest >> testWeeks [
	"The third of January 2026 is still in the first week, which began in 2025."

	self assert: '%U %W %V %G %g' gives: '00 00 01 2026 26'.
	self assert: (JinjaTimeFormat format: '%U %W %V %G' at: (DateAndTime year: 2023 month: 1 day: 1)) equals: '01 00 52 2022'
]

{ #category : 'tests' }
JinjaTimeFormatTest >> testWithoutZeros [

	self assert: '%-d %-m %-I %-H %-j' gives: '3 1 12 0 3'
]
