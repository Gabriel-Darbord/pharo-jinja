"
I run the examples in the comments of the classes. What a comment in an example says must be how the result prints.
"
Class {
	#name : 'JinjaClassCommentTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Environment',
	#package : 'Jinja-Tests',
	#tag : 'Environment'
}

{ #category : 'running' }
JinjaClassCommentTest >> commentFrom: aStream [
	"A quote is written twice inside of a comment."

	^ String streamContents: [ :result |
			  [
				  result nextPutAll: (aStream upTo: $").
				  aStream peekFor: $" ] whileTrue: [ result nextPut: $" ] ]
]

{ #category : 'running' }
JinjaClassCommentTest >> examplesIn: aComment [
	"Answer the source of each block of code."

	| examples |
	examples := OrderedCollection new.
	(aComment splitOn: '```') doWithIndex: [ :part :index |
		(index even and: [ part beginsWith: 'smalltalk' ]) ifTrue: [ examples add: (part allButFirst: 'smalltalk' size) ] ].
	^ examples
]

{ #category : 'running' }
JinjaClassCommentTest >> packageNames [

	^ #( 'Jinja' 'Jinja-ChatTemplates' 'Jinja-Inspector' ) select: [ :each | PackageOrganizer default hasPackage: each ]
]

{ #category : 'running' }
JinjaClassCommentTest >> resultsIn: aString [
	"Answer an association for each comment in the code: from what stands before it to what it says. A comment at the beginning of a line is a note, and no result."

	| results stream isInString start |
	results := OrderedCollection new.
	stream := aString readStream.
	isInString := false.
	[ stream atEnd ] whileFalse: [
			| character |
			character := stream next.
			character = $' ifTrue: [ isInString := isInString not ].
			(character = $" and: [ isInString not ]) ifTrue: [
					start := stream position.
					(start = 1 or: [ (aString at: start - 1) = Character cr ])
						ifTrue: [ stream upTo: $" ]
						ifFalse: [ results add: (aString first: start - 1) -> (self commentFrom: stream) ] ] ].
	^ results
]

{ #category : 'tests' }
JinjaClassCommentTest >> testEveryClassHasAComment [

	self packageNames do: [ :name |
		(PackageOrganizer default packageNamed: name) definedClasses do: [ :class | self assert: class hasComment ] ]
]

{ #category : 'tests' }
JinjaClassCommentTest >> testExamplesGiveWhatTheySay [

	self packageNames do: [ :name |
			(PackageOrganizer default packageNamed: name) definedClasses do: [ :class |
					(self examplesIn: class comment) do: [ :example |
							| results |
							results := self resultsIn: example.
							self denyEmpty: results.
							results do: [ :each | self assert: (Smalltalk compiler evaluate: each key) printString equals: each value ] ] ] ]
]
