"
I collect the text of a rendering, part by part, and join the parts once at the end. I signal a `JinjaLimitError` when they are longer than `limit`.
"
Class {
	#name : 'JinjaOutput',
	#superclass : 'Object',
	#instVars : [
		'parts',
		'size',
		'limit',
		'failure'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JinjaOutput class >> limit: anInteger [

	^ self new setLimit: anInteger
]

{ #category : 'accessing' }
JinjaOutput >> contents [

	| text position |
	failure ifNotNil: [ JinjaTypeError signal: failure ].
	parts size = 1 ifTrue: [ ^ parts first ].
	text := ((parts anySatisfy: [ :each | each isWideString ])
		         ifTrue: [ WideString ]
		         ifFalse: [ ByteString ]) new: size.
	position := 1.
	parts do: [ :each |
			text
				replaceFrom: position
				to: position + each size - 1
				with: each
				startingAt: 1.
			position := position + each size ].
	^ text
]

{ #category : 'writing' }
JinjaOutput >> fail: aString [
	"Something that is no text has been written. Python only finds out when it puts the parts together."

	failure ifNil: [ failure := aString ]
]

{ #category : 'initialization' }
JinjaOutput >> setLimit: anInteger [

	parts := OrderedCollection new: 64.
	size := 0.
	limit := anInteger
]

{ #category : 'accessing' }
JinjaOutput >> size [

	^ size
]

{ #category : 'writing' }
JinjaOutput >> write: aString [

	size := size + aString size.
	size > limit ifTrue: [ JinjaLimitError signal: ('the output has more than {1} characters' format: { limit }) ].
	parts addLast: aString
]
