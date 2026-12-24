"
I know what Python knows of the characters: which ones are letters, digits or printable, and how each changes to uppercase, lowercase or titlecase. One character can become several.

The tables come from Python 3.13, which has Unicode 15.1. Those of Pharo are older and differ between its versions.

```smalltalk
JinjaUnicode uppercase: 'straße'. ""'STRASSE'""
JinjaUnicode titlecase: 'they''re here'. ""'They''Re Here'""
JinjaUnicode isLetter: $é. ""true""
```

`kindData` has a run for each group of neighbours of the same kind: its length in base 36, then a character for the kind. The data of the cases has runs of code, count, step and difference, then a line of the characters that become several.
"
Class {
	#name : 'JinjaUnicode',
	#superclass : 'Object',
	#classVars : [
		'FirstKinds',
		'Folded',
		'Kinds',
		'Lowercase',
		'Starts',
		'Titlecase',
		'Uppercase'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'values' }
JinjaUnicode class >> capitalize: aString [

	aString ifEmpty: [ ^ aString ].
	^ String new: aString size streamContents: [ :stream |
			  stream nextPutAll: (self titlecaseOf: aString first).
			  2 to: aString size do: [ :index | self lowercaseAt: index of: aString on: stream ] ]
]

{ #category : 'private' }
JinjaUnicode class >> convert: aString with: aMapping [

	^ String new: aString size streamContents: [ :stream |
			  aString do: [ :each |
					  | converted |
					  converted := aMapping at: each asInteger ifAbsent: [ nil ].
					  converted ifNil: [ stream nextPut: each ] ifNotNil: [ stream nextPutAll: converted ] ] ]
]

{ #category : 'values' }
JinjaUnicode class >> digitOf: aCharacter [
	"Answer the value of a decimal digit of any alphabet. Each alphabet has its ten digits in order."

	| code |
	code := aCharacter asInteger.
	^ code < 128
		  ifTrue: [ code - 48 ]
		  ifFalse: [ code - (Starts at: (self runOf: code)) \\ 10 ]
]

{ #category : 'private' }
JinjaUnicode class >> findKindOf: aCode [

	^ Kinds at: (self runOf: aCode)
]

{ #category : 'values' }
JinjaUnicode class >> fold: aString [
	"Answer the string for a comparison that does not see the case."

	^ self convert: aString with: Folded
]

{ #category : 'private - data' }
JinjaUnicode class >> foldedData [

	^ #( '51,1,1,lj an,1,1,-7g n9,1,1,38 qq,1,1,1 r4,1,1,-u r5,1,1,-p r9,1,1,-f ra,1,1,-m s0,1,1,-1i s1,1,1,-1c s5,1,1,-1s
3vk,2e,1,0 3y0,6,1,-8 5mo,1,1,-4su 5mp,1,1,-4st 5mq,1,1,-4sk 5mr,2,1,-4si 5mt,1,1,-4sj 5mu,1,1,-4sc 5mv,1,1,-4ro
5mw,1,1,r7n 61n,1,1,-1m 69q,1,1,-5j9 xv4,28,1,-tzk'
	'67:37,37 95:jg,32 ds:2y,lo pc:qh,lk,ld q8:qt,lk,ld 13b:12d,136 61i:2w,mp 61j:38,lk 61k:3b,lm 61l:3d,lm 61m:2p,ji
61q:37,37 66o:qt,lv 66q:qt,lv,lc 66s:qt,lv,ld 66u:qt,lv,n6 680:64g,qh 681:64h,qh 682:64i,qh 683:64j,qh 684:64k,qh
685:64l,qh 686:64m,qh 687:64n,qh 688:64g,qh 689:64h,qh 68a:64i,qh 68b:64j,qh 68c:64k,qh 68d:64l,qh 68e:64m,qh
68f:64n,qh 68g:65c,qh 68h:65d,qh 68i:65e,qh 68j:65f,qh 68k:65g,qh 68l:65h,qh 68m:65i,qh 68n:65j,qh 68o:65c,qh
68p:65d,qh 68q:65e,qh 68r:65f,qh 68s:65g,qh 68t:65h,qh 68u:65i,qh 68v:65j,qh 68w:674,qh 68x:675,qh 68y:676,qh
68z:677,qh 690:678,qh 691:679,qh 692:67a,qh 693:67b,qh 694:674,qh 695:675,qh 696:676,qh 697:677,qh 698:678,qh
699:679,qh 69a:67a,qh 69b:67b,qh 69e:67k,qh 69f:q9,qh 69g:q4,qh 69i:q9,n6 69j:q9,n6,qh 69o:q9,qh 69u:67o,qh 69v:qf,qh
69w:q6,qh 69y:qf,n6 69z:qf,n6,qh 6a4:qf,qh 6aa:qh,lk,lc 6ab:qh,lk,ld 6ae:qh,n6 6af:qh,lk,n6 6aq:qt,lk,lc 6ar:qt,lk,ld
6as:qp,lv 6au:qt,n6 6av:qt,lk,n6 6b6:67w,qh 6b7:qx,qh 6b8:r2,qh 6ba:qx,n6 6bb:qx,n6,qh 6bg:qx,qh 1dkw:2u,2u 1dkx:2u,2x
1dky:2u,30 1dkz:2u,2u,2x 1dl0:2u,2u,30 1dl1:37,38 1dl2:37,38 1dlf:12s,12u 1dlg:12s,12d 1dlh:12s,12j 1dli:132,12u
1dlj:12s,12l' )
]

{ #category : 'class initialization' }
JinjaUnicode class >> initialize [

	self initializeKinds.
	Uppercase := self mappingFrom: self uppercaseData.
	Lowercase := self mappingFrom: self lowercaseData.
	Titlecase := Uppercase copy
		             addAll: (self mappingFrom: self titlecaseData);
		             yourself.
	Folded := Lowercase copy
		          addAll: (self mappingFrom: self foldedData);
		          yourself
]

{ #category : 'class initialization' }
JinjaUnicode class >> initializeKinds [

	| input starts kinds code letters |
	starts := OrderedCollection new.
	kinds := OrderedCollection new.
	letters := Dictionary new.
	self kindLetters with: self kindNumbers do: [ :letter :number | letters at: letter put: number ].
	code := 0.
	input := (self kindData reject: [ :each | each isSeparator ]) readStream.
	[ input atEnd ] whileFalse: [
			code := code + (self numberFrom: input).
			starts add: code.
			kinds add: (letters at: input next) ].
	Starts := starts asArray.
	Kinds := kinds asArray.
	FirstKinds := (0 to: 255) collect: [ :each | self findKindOf: each ]
]

{ #category : 'testing' }
JinjaUnicode class >> isAlphanumeric: aCharacter [

	^ (self kindOf: aCharacter) anyMask: 1 + 2
]

{ #category : 'testing' }
JinjaUnicode class >> isCased: aCharacter [
	"Answer whether the character is an uppercase, lowercase or titlecase one."

	^ (self kindOf: aCharacter) anyMask: 512
]

{ #category : 'testing' }
JinjaUnicode class >> isDecimal: aCharacter [

	^ (self kindOf: aCharacter) anyMask: 8
]

{ #category : 'testing' }
JinjaUnicode class >> isDigit: aCharacter [

	^ (self kindOf: aCharacter) anyMask: 4
]

{ #category : 'private' }
JinjaUnicode class >> isEndOfWord: anIndex in: aString [

	| before after |
	before := anIndex - 1.
	[ before > 0 and: [ self isIgnorable: (aString at: before) ] ] whileTrue: [ before := before - 1 ].
	(before > 0 and: [ self isCased: (aString at: before) ]) ifFalse: [ ^ false ].
	after := anIndex + 1.
	[ after <= aString size and: [ self isIgnorable: (aString at: after) ] ] whileTrue: [ after := after + 1 ].
	^ (after <= aString size and: [ self isCased: (aString at: after) ]) not
]

{ #category : 'testing' }
JinjaUnicode class >> isIdentifierPart: aCharacter [

	^ (self kindOf: aCharacter) anyMask: 64
]

{ #category : 'testing' }
JinjaUnicode class >> isIdentifierStart: aCharacter [

	^ (self kindOf: aCharacter) anyMask: 32
]

{ #category : 'testing' }
JinjaUnicode class >> isIgnorable: aCharacter [
	"Answer whether the character does not end a word, such as an accent or an apostrophe."

	^ (self kindOf: aCharacter) anyMask: 1024
]

{ #category : 'testing' }
JinjaUnicode class >> isLetter: aCharacter [

	^ (self kindOf: aCharacter) anyMask: 1
]

{ #category : 'testing' }
JinjaUnicode class >> isLowercase: aCharacter [

	^ (self kindOf: aCharacter) anyMask: 256
]

{ #category : 'testing' }
JinjaUnicode class >> isNumeric: aCharacter [

	^ (self kindOf: aCharacter) anyMask: 2
]

{ #category : 'testing' }
JinjaUnicode class >> isPrintable: aCharacter [

	^ (self kindOf: aCharacter) anyMask: 16
]

{ #category : 'testing' }
JinjaUnicode class >> isUppercase: aCharacter [

	^ (self kindOf: aCharacter) anyMask: 128
]

{ #category : 'private - data' }
JinjaUnicode class >> kindData [

	^ '0AwB7V1B6V1B1IaV1B6PqB3V1J1V1SqB4AyB7V1B1S1B2U1B1V1B2E2V1S1B1Y1V1E1S1B1D3B1PnB1P7SoB1S8P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P
1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S2P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S2P1S1P1S1P
1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P2S1P1S1P1S3P2S1P1S1P2S1P3S2P4S1P2S1P
3S3P2S1P2S1P1S1P1S1P2S1P1S2P1S1P2S1P3S1P1S1P2S2K1P1S3K4P1N1S1P1N1S1P1N1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S2P1S1P1S1P1S1P1S
1P1S1P1S1P1S1P1S1P1S2P1N1S1P1S1P3S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P
1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S7P2S1P2S2P1S1P4S1P1S1P1S1P1S1P1S1xK1Sr(9#7(2V4#cVe(5V7#1V1#1VhY1x&1Y16P1S1P1S1#1V1P1S1A
2%1S3B1P1A4V2P1Y1P3A1P1A1P2S1PhA1P9SzP1S2P3S3P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S5P1S1B1P1S1P2S2P1fS1cP1S1P1S
1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1B1Y5V2P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P
1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P2S1P1S1P1S1P1S1P1S1P1S1P1S2P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P
1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P
1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1A1P12A2#1B5V1S15B2A2B3A1Y19B1Y1B1Y2B1Y2B1Y1A8KrA4K4B1V1AbU6BaYbB1U1B3Kw#1KaYlIaB4K2Y
1K2rB1K1Y7U1B1Y6#2Y2B1Y4K2IaK3B2K1BeA1U1K1Y1KuYrA2K2hYbK1AeIaKxY9#2B4#1A2Y1B2KmY4#1Y9#1Y3#1Y5A2BfA1KpY3A2B1A1KbA5KoV1K6A
1U2A6Y8K15#1YoU1YwF1K1iY1F1Y1K1F3Y8F4Y1F2K1Y7KaY2B2IaB1#1KfY1F2A1K8A2K2A2KmA1K7A1K1A3K4A2Y1K1F3Y4A2F2A2F2Y1K1A8F1A4K2A1K
3Y2A2IaK2B2D6B2K1B1Y1A2Y2F1A1K6A4K2A2KmA1K7A1K2A1K2A1K2A2Y1A1F3Y2A4Y2A2Y3A3Y1A7K4A1K1A7IaY2K3Y1B1AaY2F1A1K9A1K3A1KmA1K7A
1K2A1K5A2Y1K1F3Y5A1Y2F1A1F2Y1A2K1AfK2Y2A2IaB2A7K1Y6A1Y1F2A1K8A2K2A2KmA1K7A1K2A1K5A2Y1K1F1Y1F1Y4A2F2A2F2Y1A7Y2F1A4K2A1K3Y
2A2IaB1K1D6AaY1K1A1K6A3K3A1K4A3K2A1K1A1K2A3K2A3K3A3KcA4F2Y1F2A3F3A1F3Y1A2K1A6F1AeIaD3B8A5Y1F3Y1K8A1K3A1KnA1KgA2Y1K1Y3F4A
1Y3A1Y4A7Y2A1K3A2K1A2K2Y2A2IaA7B1D7B1K1Y1F2B1K8A1K3A1KnA1KaA1K5A2Y1K1F1Y1F5A1Y1F2A1F2Y2A7F2A6K2A1K2Y2A2IaA1K2F1AcY2F2K9A
1K3A1K15Y2K1F3Y4A1F3A1F3Y1K1B1A4K3F1D7K3Y2A2IaD9B1K6A1Y1F2A1KiA3KoA1K9A1K1A2K7A3Y1A4F3Y3A1Y1A1F8A6IaA2F2B1AcK1cY1K1G1Y7A
4B1K6#1Y8B1IaB2A11K2A1K1A1K5A1KoA1K1A1KaY1K1G1Y9K1A2K5A1#1A1Y7A1IaA2K4AwK1BnY2B6IaDaB1Y1B1Y1B1Y1B4F2K8A1K10A4YeF1Y5B1Y2K
5YbA1Y10A1B8Y1B6A1BdA11K17F2Y4F1Y6F1Y2F2Y2K1IaB6K6F2Y2K4Y3K1F3K2F7K3Y4KdY1F2Y2F6Y1K1F1IaF3Y1B2P12A1P1A5P1A2S17B1(1S3K95A
1K4A2K7A1K1A1K4A2K15A1K4A2KxA1K4A2K7A1K1A1K4A2KfA1K1lA1K4A2K1vA2Y3B9H9DbA3KgBaA6P2eA2S6A2B1Kh8B2KhA1KqB2A3K23B3L3K8A7KiY
3F1A9KjY2F1B2A9KiY2AcKdA1K3A1Y2AcK1gY2F1Y7F8Y1F2YbB3#1B4K1Y1A2IaA6DaA6BbY3U1Y1IaA6Kz#1K1hA7K5!2KyY1K1A5K1yAaKvA1Y3F4Y2F
3A4F2Y1F6Y3A4B1A3B2IaKuA2K5AbK18A4KqA6IaH1A3ByKnY2F2Y1A2B2K1hF1Y1F1Y7A1Y1F1Y1F2Y8F6YaA2Y1IaA6IaA6B7#1B6A2YeV1YgA1dY4F1K
1bY1F1Y5F1Y1F5Y1F2K8A3IaBhY9BbA1Y2F1KuF1Y4F2Y2F1Y3K2IaK18Y1F1Y2F3Y1F1Y3F2A8B4K10F8Y8F2Y2A3B5IaA3K3IaKu#6B2S9A7P17A2P3B8A
8Y3B1YdF1Y7K4Y1K6Y1K2F1Y2K1A5S18(1rSd(1Sy(11Y1sP1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P
1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P
1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S9P1S1P1S1P1S1P
1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P
1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S9P8S6A2P6A2S8P8S8P8S6A2P6A2S8A1P1A1P1A1P1A1P1S8P8SeA2S8N8S
8N8S8N8S5A1S2P4N1V1S1V3S3A1S2P4N1V3S4A2S2P4A1V3S8P5V3A2S3A1S2P4N1V2AcU1X2U2B8V2BaV1B2V1A2U5A1BfF2BjF1BaA1U5A1UaE1(1A2E6B
5(1EaB5A1(dA3BxAfYdV4Y1V3YcAfB2P1B4P1B2S1P3S2P3S1B1P1B2J1P5B6P1B1P1B1P1B1P4J1S1P4S1K4S1B2S2P2B5P1S4B4S1B1DgQgTgL3P1S1L4D
1B2A4BifApBbAlE9DbE9DbE9DbBqOqRqE1DaE9D1E1BhiE9D1E9D1E9D1BrkA2BwA1B2xP1cS1cP1S1P3S2P1S1P1S1P1S1P4S1P1S2P1S6(2P3S1P1S1P1S
1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S
1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S2B6P1S1P1S1Y3P1S1A5B4D1B2S12A1S1A5S1A2K1kA7#1B1AeY1K
nA9K7A1K7A1K7A1K7A1K7A1K7A1K7A1K7A1YwB1bW1B1aAyBqA1B2hAcB5yAqBgA1B4#1K1L1BpL9Y4F2B1#5B2L3#1K1B3A1K2eA2Y2V2#2K1B1K2iF1#3K
1A5K17A1K2mA1B2D4BaKwB10AbB1KgBvA1DaBuD8B1DfBwDaB13DfB8wK5M1K3hM1KpyM1KmaM1K3n6B1sM1K2M1K3M1K1M1KqM1K1kM1K1aM1K7M1K1M1K
lM1KiM2KuM1K8M1K10M1K2qM1K3cM1KsM1K71M1K1tM1KyM1K1M1K1M1KczM1K1M3K6M1K38M4KlyM1KetM1K7M1K134M1K3nM2KcM3K1M1KqnM1K19M1K
25M1Kw5M1K11nM1KdjM1KwfM1KknM1KmM1KnrM1K1awM1KpxM1K1ohM1K4M1K3gM1KylM1KiiM1KafM1K10M1K5M1K17M1K3hM1K1su#1KvrA3B1jA9K
14#6B2K7g#1B3KgIaK2AkP1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1K1Y1V3B
1YaB1#1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1(2Y2K1yLaY2B6A8Vn#9V2P1S1P1S1P1S1P1S1P1S1P1S1P1S3P1S1P1S
1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1(1S
8P1S1P1S1P2S1P1S1P1S1P1S1P1S1#1V2P1S1P1S1K1P1S1P1S3P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P1S1P5S1P5S1P1S1P1S1P1S1P1S1P1S1P
1S1P1S1P4S1P1S1A5P1S1A1S1A1S1P1S1P1S1Ao(3P1S1K1(2S1K7Y1K3Y1K4Y1KnF2Y2F1B4Y1A3D6B4A6K1gB4A8F2K1eFgY2A8B2IaA6YiK6B3K1B1K2Y
1IaKsY8B2KnYbF2AbB1KtA3Y3F1K1bY1F2Y4F2Y2F3BdA1#1IaA4B2K5Y1#1K9IaK5A1K15Y6F2Y2F2Y2A9K3Y1K8Y1F1A2IaA2B4Kg#1K6B3K1F1Y1F1K
1eY1K1Y3K2Y2K5Y2K1Y1K1AoK2#1B2KbF1Y2F2B2K1#2F1Y1AaK6A2K6A2K6A9K7A1K7A1S17V1(4S9(1V2A4S28KzF2Y1F2Y1F2B1F1Y1A2IaA6K8mcAcK
nA4K1dA6isK2zM1K7M1K4M1K1lM1KuM1K1M1K15M1K34A2K2yA12S7AcS5A5K1Y1KaB1KdA1K5A1K1A1K2A1K2A1K30VhAgK3vC6K62BiK1sA2K1iA7B1AwK
aC2B4YgB3V1B6A6YgB3F2BoF3B2V1A1B1V1BhA1B4A4C1K1C1K1C1A1C1K1C1K1C1K1C1K1C1K3iA2U1A1B6V1B6V1B1IaV1B6PqB3V1F1V1SqBaF1Ka#1K
19Z2KvA3K6A2K6A2K6A2K3A3B3V1B3A1B7AaU3B2A2KcA1KqA1KjA1K2A1KfA2KeAyK3fA5B3A4D19A3B9L1hD4BhD2B3A1BdA3B1A1bB19Y1A3mKtA3K1dA
fY1DrA4KwD4A9KkL1K8L1A5K12Y5A5KuA1B1K10A4K8B1L5A16P14S14K26A2IaA6P10A4S10A4K14A8K1gAbB1PbA1PfA1P7A1P2A1SbA1SfA1S7A1S2A
1vK8nA9KmAaK8Ao(1#2(3A1(16A1(9A1xK6A2K1A1K18A1K2A3K1A2KnA1B1D8KnB2D7KvA8D9A1cKjA1K2A5D5KmD6A3B1KqA5B1A1sK1kA4D2K2DgA2D
1aK1Y3A1Y2A5Y4K4A1K3A1KtA2Y3A4Y1E4D5A7B9A7KtD2B1KtD3AwK8B1KsY2A4D5B7A9K1iA3B7KmA2D8KjA5D8KiA7B4AcD7A28K21A1jP1fAdS1fA7D
6K10Y4A8IaA86E9DmA1K16A1Y2B1A2K2A23Y3KtDaK1A8KmYbD4B5AmKiY4B4A12KlD7AkKnA9F1Y1F1K1hYfB7A4E9DbIaY1K2Y2K1A9Y3F1K19F3Y4F2Y
2B2U1B4Y1AaU1A2KpA7IaA6Y3K10Y5F1Y8A1IaB4K1F2K1A8KzY1B2K1A9Y2F1K1cF3Y9F2K4B4Y4B1F1Y1IaK1B1K1B3A1DkAbKiA1KpF3Y3F2Y1F1Y2B6Y
1K2Y1A1qK7A1K1A1K4A1KfA1KaB1A6K1bY1F3Y8A5IaA6Y2F2A1K8A2K2A2KmA1K7A1K2A1K5A1Y2K1F2Y1F4A2F2A2F3A2K1A6F1A5K5F2A2Y7A3Y5A3vK
1hF3Y8F2Y3F1Y1K4B5IaB2A1B1Y1K3AuK1cF3Y6F1Y1F4Y2F1Y2K2B1K1A8IaA4mK1bF3Y4A2F4Y2F1Y2BnK4Y2AyK1cF3Y8F2Y1F1Y2B3K1AbIaA6BdAjK
17Y1F1Y1F2Y6F1Y1K1B1A6IaA1iKrA2Y3F2Y4F1Y5A4IaD2B4K7A55K18F3Y9F1Y2B1A2sPwSwIaD9AcK8A2K1A2K8A1K2A1KoF6A1F2A2Y2F1Y1K1F1K1F
1Y1B3A9IaA1yK8A2K13F3Y4A2Y2F4Y1K1B1K1F1ArK1YaK14Y6F1K1Y4B8Y1A8K1Y6F2Y3K1aYdF1Y2B3K1B5AdK21A7BaA6uK9A1K11F1Y7A1Y6F1Y1K1B
5AaIaDjA3B2KuA2YmA1F1Y7F1Y2F1Y2A21K7A1K2A1K12Y6A3Y1A1Y2A1Y7K1Y1A8IaA6K6A1K2A1KwF5A1Y2A1F2Y1F1Y1K1A7IaA8mKjY2F2B2A7Y2K1F
1KdA1KyF2Y5A3F2Y1F1Y1BdIaA2eK1AfDlBtAdB1KpmA2uL33A1B5AbK5gA218K2pB2AdKtsUgY1K6YfA33eKg7A6ntKftA7KvA1IaA4B2K27A1IaA6KuA2Y
5B1AaK1cY7B9#4B2AaIaA1D7A1KlA5KjAj4PwSwDnB4A2tK23A4Y1K1F1jA7Y4#dA1s#2B1#1Y1AbF2AeK4qgA8KyeA16K9A6w7#4A1#7A1#2A1K83AfK1A
tK3A2K1AeK4A8Kb0A1s4K2zA5KdA3K9A7KaA2B1Y2B1U4A3mkY1aA2YnA9B38A1oB6uAaB13A2B1oF2Y3B3F6U8Y8B2Y7BuY4B1pAlB1uY3B1A3eDkAcDkA
cB2fA9DpA3rPqSqPqS7A1SiPqSqP1A1P2A2P1A2P2A2P4A1P8S4A1S1A1S7A1SbPqSqP2A1P4A2P8A1P7A1SqP2A1P4A1P5A1P1A3P7A1SqPqSqPqSqPqSqP
qSqPqSqPqSsA2PpB1SpB1S6PpB1SpB1S6PpB1SpB1S6PpB1SpB1S6PpB1SpB1S6P1S1A2I1eBe8Y1jB4Y1eB8Y1BeY1B7AfY5A1YfAuoSaK1SkA6S6A5xY7A
1YhA2Y7A1Y2A1Y5A5(1qAxY1A34K19A3Y7#7A2IaA4K1B1A8wKuY1AhK18Y4IaA5B1AcwKr#1Y4IaAkmK7A1K4A1K2A1KfA1K5hA2D9Y7A15PySyY7#1A4I
aA4B2AltD1nB1D3B1D4A24D19B1DfA5eK4A1KrA1K2A1K1A2K1A1KaA1K4A1K1A1K1A6K1A4K1A1K1A1K1A1K3A1K2A1K1A2K1A1K1A1K1A1K1A1K1A1K2A
1K1A2K4A1K7A1K4A1K4A1K1A1KaA1KhA5K3A1K5A1KhA1gB2A7iB18A4B2sAcBfA2BfA1BfA1B11AaEbD2BzOqB6OqB6OqB10A1kBtAdB18A4B9A7B2AeB6A
4aB6zV5Bk8A4BhA3BdA3B3bA4B2nA6BcA4B1AfBcA4B1kA8BaA6B14A8BuA2B2A26B9gAcBeA2BdA3B9A7B1aA1B7A8BeA4B9A7B9A7B43A1B1jA11IaAsmK
1M1K2qM1K3hM1K1qM1K1l4M1K2gM1K8M1KfM1K99M1KiM1KrM1K4tyM1K16vM1K3giM1K7rlM1KdiqAwK37eA6K66A2K4g2AeK5rlAfKhaA1wiK40M1Kb1A
15uK3t7A5K38gAf975U1AuU2oA3kY6oA'
]

{ #category : 'private - data' }
JinjaUnicode class >> kindLetters [

	^ 'ABCDEFGHIJKLMNOPQRSTUVWXYZ!#%&('
]

{ #category : 'private - data' }
JinjaUnicode class >> kindNumbers [
	"Answer what the letters of kindData mean, in the order of kindLetters. Each bit is an answer of Python."

	^ #(0 16 17 18 22 80 81 86 94 112 113 114 115 625 656 753 754 784 881 882 1024 1040 1041 1088 1104 1105 1136 1137 1297 1360 1393)
]

{ #category : 'private' }
JinjaUnicode class >> kindOf: aCharacter [

	| code |
	code := aCharacter asInteger.
	^ code < 256
		  ifTrue: [ FirstKinds at: code + 1 ]
		  ifFalse: [ self findKindOf: code ]
]

{ #category : 'values' }
JinjaUnicode class >> lowercase: aString [

	aString isAsciiString ifTrue: [ ^ aString asString asLowercase ].
	(aString includes: self sigma) ifFalse: [ ^ self convert: aString with: Lowercase ].
	^ String streamContents: [ :stream | 1 to: aString size do: [ :index | self lowercaseAt: index of: aString on: stream ] ]
]

{ #category : 'private' }
JinjaUnicode class >> lowercaseAt: anIndex of: aString on: aStream [
	"The Greek letter sigma has another form at the end of a word."

	| character |
	character := aString at: anIndex.
	(character = self sigma and: [ self isEndOfWord: anIndex in: aString ]) ifTrue: [ ^ aStream nextPut: (Character value: 16r3C2) ].
	aStream nextPutAll: (Lowercase at: character asInteger ifAbsent: [ character asString ])
]

{ #category : 'private - data' }
JinjaUnicode class >> lowercaseData [

	^ #( '1t,q,1,w 5c,n,1,w 60,7,1,w 74,o,2,1 8i,3,2,1 8p,8,2,1 96,n,2,1 ag,1,1,-3d ah,3,2,1 ap,1,1,5u aq,2,2,1 au,1,1,5q
av,1,1,1 ax,2,1,5p az,1,1,1 b2,1,1,27 b3,1,1,5m b4,1,1,5n b5,1,1,1 b7,1,1,5p b8,1,1,5r ba,1,1,5v bb,1,1,5t bc,1,1,1
bg,1,1,5v bh,1,1,5x bj,1,1,5y bk,3,2,1 bq,1,1,62 br,1,1,1 bt,1,1,62 bw,1,1,1 by,1,1,62 bz,1,1,1 c1,2,1,61 c3,2,2,1
c7,1,1,63 c8,1,1,1 cc,1,1,1 ck,1,1,2 cl,1,1,1 cn,1,1,2 co,1,1,1 cq,1,1,2 cr,9,2,1 da,9,2,1 dt,1,1,2 du,2,2,1 dy,1,1,-2p
dz,1,1,-1k e0,k,2,1 f4,1,1,-3m f6,9,2,1 fu,1,1,8bv fv,1,1,1 fx,1,1,-4j fy,1,1,8bs g1,1,1,1 g3,1,1,-5f g4,1,1,1x
g5,1,1,1z g6,5,2,1 og,2,2,1 om,1,1,1 ov,1,1,38 p2,1,1,12 p4,3,1,11 p8,1,1,1s pa,2,1,1r pd,h,1,w pv,9,1,w r3,1,1,8
rc,c,2,1 s4,1,1,-1o s7,1,1,1 s9,1,1,-7 sa,1,1,1 sd,3,1,-3m sg,g,1,28 sw,w,1,w v4,h,2,1 wa,r,2,1 xs,1,1,f xt,7,2,1
y8,1c,2,1 10x,12,1,1c 3a8,12,1,5ls 3bb,1,1,5ls 3bh,1,1,5ls 3vk,28,1,tzk 3xs,6,1,8 5n4,17,1,-2bk 5od,3,1,-2bk 5xc,23,2,1
61q,1,1,-5vj 61s,1c,2,1 64o,8,1,-8 654,6,1,-8 65k,8,1,-8 660,8,1,-8 66g,6,1,-8 66x,4,2,-8 67c,8,1,-8 688,8,1,-8
68o,8,1,-8 694,8,1,-8 69k,2,1,-8 69m,2,1,-22 69o,1,1,-9 6a0,4,1,-2e 6a4,1,1,-9 6ag,2,1,-8 6ai,2,1,-2s 6aw,2,1,-8
6ay,2,1,-34 6b0,1,1,-7 6bc,2,1,-3k 6be,2,1,-3i 6bg,1,1,-9 6jq,1,1,-5st 6ju,1,1,-6gv 6jv,1,1,-6di 6k2,1,1,s 6lc,g,1,g
6mb,1,1,1 792,q,1,q 8ow,1c,1,1c 8rk,1,1,1 8rm,1,1,-8af 8rn,1,1,-2xy 8ro,1,1,-89z 8rr,3,2,1 8rx,1,1,-8bg 8ry,1,1,-8al
8rz,1,1,-8bj 8s0,1,1,-8bi 8s2,1,1,1 8s5,1,1,1 8se,2,1,-8cf 8sg,1e,2,1 8vf,2,2,1 8vm,1,1,1 wu8,n,2,1 ww0,e,2,1 x0i,7,2,1
x0y,v,2,1 x2x,2,2,1 x31,1,1,-r9g x32,5,2,1 x3f,1,1,1 x3h,1,1,-wmg x3k,2,2,1 x3q,a,2,1 x4a,1,1,-wn8 x4b,1,1,-wnj
x4c,1,1,-wnf x4d,1,1,-wn5 x4e,1,1,-wn8 x4g,1,1,-wlu x4h,1,1,-wmi x4i,1,1,-wlx x4j,1,1,ps x4k,8,2,1 x50,1,1,-1c
x51,1,1,-wn7 x52,1,1,-raw x53,2,2,1 x5c,1,1,1 x5i,2,2,1 x6d,1,1,1 1ee9,q,1,w 1fcw,14,1,14 1fhs,10,1,14 1fn4,b,1,13
1fng,f,1,13 1fnw,7,1,13 1fo4,2,1,13 1h1c,1f,1,1s 1jfk,w,1,w 20cg,w,1,w 2olc,y,1,y'
	'8g:2x,lj' )
]

{ #category : 'class initialization' }
JinjaUnicode class >> mappingFrom: anArray [
	"Answer a dictionary from the code of a character to the characters that it becomes."

	| mapping |
	mapping := Dictionary new.
	(anArray first substrings: Character separators) do: [ :run |
			| numbers |
			numbers := (run splitOn: $,) collect: [ :each | self numberFrom: each readStream ].
			0 to: numbers second - 1 do: [ :index |
					| code |
					code := numbers first + (index * numbers third).
					mapping at: code put: (String with: (Character value: code + numbers fourth)) ] ].
	(anArray second substrings: Character separators) do: [ :entry |
			| parts |
			parts := entry splitOn: $:.
			mapping
				at: (self numberFrom: parts first readStream)
				put: ((parts second splitOn: $,) collect: [ :each | Character value: (self numberFrom: each readStream) ] as: String) ].
	^ mapping
]

{ #category : 'class initialization' }
JinjaUnicode class >> numberFrom: aStream [
	"Read a number in base 36, with small letters as digits."

	| isNegative number |
	isNegative := aStream peekFor: $-.
	number := 0.
	[ aStream atEnd not and: [ aStream peek isDigit or: [ aStream peek between: $a and: $z ] ] ] whileTrue: [
		number := number * 36 + aStream next asUppercase digitValue ].
	^ isNegative
		  ifTrue: [ number negated ]
		  ifFalse: [ number ]
]

{ #category : 'private' }
JinjaUnicode class >> runOf: aCode [
	"Answer the index of the group of characters that has this one."

	| low high |
	low := 1.
	high := Starts size.
	[ low < high ] whileTrue: [
			| middle |
			middle := low + high + 1 // 2.
			(Starts at: middle) <= aCode
				ifTrue: [ low := middle ]
				ifFalse: [ high := middle - 1 ] ].
	^ low
]

{ #category : 'private' }
JinjaUnicode class >> sigma [

	^ Character value: 16r3A3
]

{ #category : 'values' }
JinjaUnicode class >> swapCase: aString [

	^ String new: aString size streamContents: [ :stream |
			  1 to: aString size do: [ :index |
					  | character |
					  character := aString at: index.
					  (self isUppercase: character)
						  ifTrue: [ self lowercaseAt: index of: aString on: stream ]
						  ifFalse: [
								  (self isLowercase: character)
									  ifTrue: [ stream nextPutAll: (Uppercase at: character asInteger ifAbsent: [ character asString ]) ]
									  ifFalse: [ stream nextPut: character ] ] ] ]
]

{ #category : 'values' }
JinjaUnicode class >> titlecase: aString [
	"Each group of letters begins with a large one."

	| isInside |
	isInside := false.
	^ String new: aString size streamContents: [ :stream |
			  1 to: aString size do: [ :index |
					  | character |
					  character := aString at: index.
					  isInside
						  ifTrue: [ self lowercaseAt: index of: aString on: stream ]
						  ifFalse: [ stream nextPutAll: (self titlecaseOf: character) ].
					  isInside := self isCased: character ] ]
]

{ #category : 'private - data' }
JinjaUnicode class >> titlecaseData [

	^ #( 'ck,1,1,1 cl,1,1,0 cm,1,1,-1 cn,1,1,1 co,1,1,0 cp,1,1,-1 cq,1,1,1 cr,1,1,0 cs,1,1,-1 dt,1,1,1 du,1,1,0 dv,1,1,-1
3bk,17,1,0 3ct,3,1,0 680,8,1,8 688,8,1,0 68g,8,1,8 68o,8,1,0 68w,8,1,8 694,8,1,0 69f,1,1,9 69o,1,1,0 69v,1,1,9
6a4,1,1,0 6b7,1,1,9 6bg,1,1,0'
	'67:2b,37 13b:111,136 69e:69m,n9 69g:p2,n9 69j:pd,n6,n9 69u:6a2,n9 69w:p5,n9 69z:pj,n6,n9 6b6:6be,n9 6b8:pb,n9
6bb:q1,n6,n9 1dkw:1y,2u 1dkx:1y,2x 1dky:1y,30 1dkz:1y,2u,2x 1dl0:1y,2u,30 1dl1:2b,38 1dl2:2b,38 1dlf:11g,12u
1dlg:11g,12d 1dlh:11g,12j 1dli:11q,12u 1dlj:11g,12l' )
]

{ #category : 'private' }
JinjaUnicode class >> titlecaseOf: aCharacter [

	^ Titlecase at: aCharacter asInteger ifAbsent: [ aCharacter asString ]
]

{ #category : 'values' }
JinjaUnicode class >> uppercase: aString [

	aString isAsciiString ifTrue: [ ^ aString asString asUppercase ].
	^ self convert: aString with: Uppercase
]

{ #category : 'private - data' }
JinjaUnicode class >> uppercaseData [

	^ #( '2p,q,1,-w 51,1,1,kn 68,n,1,-w 6w,7,1,-w 73,1,1,3d 75,o,2,-1 8h,1,1,-6g 8j,3,2,-1 8q,8,2,-1 97,n,2,-1 ai,3,2,-1
an,1,1,-8c ao,1,1,5f ar,2,2,-1 aw,1,1,-1 b0,1,1,-1 b6,1,1,-1 b9,1,1,2p bd,1,1,-1 be,1,1,4j bi,1,1,3m bl,3,2,-1
bs,1,1,-1 bx,1,1,-1 c0,1,1,-1 c4,2,2,-1 c9,1,1,-1 cd,1,1,-1 cf,1,1,1k cl,1,1,-1 cm,1,1,-2 co,1,1,-1 cp,1,1,-2 cr,1,1,-1
cs,1,1,-2 cu,8,2,-1 d9,1,1,-27 db,9,2,-1 du,1,1,-1 dv,1,1,-2 dx,1,1,-1 e1,k,2,-1 f7,9,2,-1 fw,1,1,-1 fz,2,1,8cf
g2,1,1,-1 g7,5,2,-1 gg,1,1,8bj gh,1,1,8bg gi,1,1,8bi gj,1,1,-5u gk,1,1,-5q gm,2,1,-5p gp,1,1,-5m gr,1,1,-5n gs,1,1,wnj
gw,1,1,-5p gx,1,1,wnf gz,1,1,-5r h1,1,1,wmg h2,1,1,wn8 h4,1,1,-5t h5,1,1,-5v h6,1,1,wn8 h7,1,1,8af h8,1,1,wn5
hb,1,1,-5v hd,1,1,8al he,1,1,-5x hh,1,1,-5y hp,1,1,89z hs,1,1,-62 hu,1,1,wn7 hv,1,1,-62 hz,1,1,wmi i0,1,1,-62
i1,1,1,-1x i2,2,1,-61 i4,1,1,-1z ia,1,1,-63 il,1,1,wlx im,1,1,wlu n9,1,1,2c oh,2,2,-1 on,1,1,-1 or,3,1,3m q4,1,1,-12
q5,3,1,-11 q9,h,1,-w qq,1,1,-v qr,9,1,-w r0,1,1,-1s r1,2,1,-1r r4,1,1,-1q r5,1,1,-1l r9,1,1,-1b ra,1,1,-1i rb,1,1,-8
rd,c,2,-1 s0,1,1,-2e s1,1,1,-28 s2,1,1,7 s3,1,1,-38 s5,1,1,-2o s8,1,1,-1 sb,1,1,-1 ts,w,1,-w uo,g,1,-28 v5,h,2,-1
wb,r,2,-1 xu,7,2,-1 y7,1,1,-f y9,1c,2,-1 129,12,1,-1c 3bk,17,1,2bk 3ct,3,1,2bk 3y0,6,1,-8 5mo,1,1,-4tq 5mp,1,1,-4tp
5mq,1,1,-4tg 5mr,2,1,-4te 5mt,1,1,-4tf 5mu,1,1,-4t8 5mv,1,1,-4rp 5mw,1,1,r7m 5tl,1,1,r9g 5tp,1,1,2xy 5u6,1,1,raw
5xd,23,2,-1 61n,1,1,-1n 61t,1c,2,-1 64g,8,1,8 64w,6,1,8 65c,8,1,8 65s,8,1,8 668,6,1,8 66p,4,2,8 674,8,1,8 67k,2,1,22
67m,4,1,2e 67q,2,1,2s 67s,2,1,3k 67u,2,1,34 67w,2,1,3i 69c,2,1,8 69q,1,1,-5k5 6a8,2,1,8 6ao,2,1,8 6at,1,1,7 6ku,1,1,-s
6ls,g,1,-g 6mc,1,1,-1 79s,q,1,-q 8q8,1c,1,-1c 8rl,1,1,-1 8rp,1,1,-8bv 8rq,1,1,-8bs 8rs,3,2,-1 8s3,1,1,-1 8s6,1,1,-1
8sh,1e,2,-1 8vg,2,2,-1 8vn,1,1,-1 8w0,12,1,-5ls 8x3,1,1,-5ls 8x9,1,1,-5ls wu9,n,2,-1 ww1,e,2,-1 x0j,7,2,-1 x0z,v,2,-1
x2y,2,2,-1 x33,5,2,-1 x3g,1,1,-1 x3l,2,2,-1 x3o,1,1,1c x3r,a,2,-1 x4l,8,2,-1 x54,2,2,-1 x5d,1,1,-1 x5j,2,2,-1
x6e,1,1,-1 xub,1,1,-ps xv4,28,1,-tzk 1ef5,q,1,-w 1fe0,14,1,-14 1fiw,10,1,-14 1fo7,b,1,-13 1foj,f,1,-13 1foz,7,1,-13
1fp7,2,1,-13 1h34,1f,1,-1s 1jgg,w,1,-w 20dc,w,1,-w 2oma,y,1,-y'
	'67:2b,2b 95:jg,26 ds:22,lo pc:pl,lk,ld q8:px,lk,ld 13b:111,11u 61i:20,mp 61j:2c,lk 61k:2f,lm 61l:2h,lm 61m:1t,ji
66o:px,lv 66q:px,lv,lc 66s:px,lv,ld 66u:px,lv,n6 680:64o,pl 681:64p,pl 682:64q,pl 683:64r,pl 684:64s,pl 685:64t,pl
686:64u,pl 687:64v,pl 688:64o,pl 689:64p,pl 68a:64q,pl 68b:64r,pl 68c:64s,pl 68d:64t,pl 68e:64u,pl 68f:64v,pl
68g:65k,pl 68h:65l,pl 68i:65m,pl 68j:65n,pl 68k:65o,pl 68l:65p,pl 68m:65q,pl 68n:65r,pl 68o:65k,pl 68p:65l,pl
68q:65m,pl 68r:65n,pl 68s:65o,pl 68t:65p,pl 68u:65q,pl 68v:65r,pl 68w:67c,pl 68x:67d,pl 68y:67e,pl 68z:67f,pl
690:67g,pl 691:67h,pl 692:67i,pl 693:67j,pl 694:67c,pl 695:67d,pl 696:67e,pl 697:67f,pl 698:67g,pl 699:67h,pl
69a:67i,pl 69b:67j,pl 69e:69m,pl 69f:pd,pl 69g:p2,pl 69i:pd,n6 69j:pd,n6,pl 69o:pd,pl 69u:6a2,pl 69v:pj,pl 69w:p5,pl
69y:pj,n6 69z:pj,n6,pl 6a4:pj,pl 6aa:pl,lk,lc 6ab:pl,lk,ld 6ae:pl,n6 6af:pl,lk,n6 6aq:px,lk,lc 6ar:px,lk,ld 6as:pt,lv
6au:px,n6 6av:px,lk,n6 6b6:6be,pl 6b7:q1,pl 6b8:pb,pl 6ba:q1,n6 6bb:q1,n6,pl 6bg:q1,pl 1dkw:1y,1y 1dkx:1y,21 1dky:1y,24
1dkz:1y,1y,21 1dl0:1y,1y,24 1dl1:2b,2c 1dl2:2b,2c 1dlf:11g,11i 1dlg:11g,111 1dlh:11g,117 1dli:11q,11i 1dlj:11g,119' )
]
