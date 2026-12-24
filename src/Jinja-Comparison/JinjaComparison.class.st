"
I do again what Python did for all cases of a file, and keep those with another result. The script comparison/references.sh of the repository makes the files.

```smalltalk
(JinjaComparison file: '/tmp/jinja-comparison/jinja-tests.json') run; report
```

A difference that is meant has its reason in `knownDifferences`. Any other one is a fault of this library until somebody shows that it is not.
"
Class {
	#name : 'JinjaComparison',
	#superclass : 'Object',
	#instVars : [
		'cases',
		'differences',
		'known'
	],
	#category : 'Jinja-Comparison',
	#package : 'Jinja-Comparison'
}

{ #category : 'instance creation' }
JinjaComparison class >> file: aFileReferenceOrString [
	"The file is one JSON object with all cases, or has a case on each line."

	^ aFileReferenceOrString asFileReference readStreamDo: [ :stream |
			  self on: (aFileReferenceOrString asFileReference extension = 'jsonl'
					   ifTrue: [ stream upToEnd lines collect: [ :each | STONJSON fromString: each ] ]
					   ifFalse: [ (STONJSON fromStream: stream) at: 'cases' ]) ]
]

{ #category : 'accessing' }
JinjaComparison class >> knownDifferences [
	"Answer the reasons for the differences that are meant: the test, the numbers of its cases, and the reason."

	^ #( #( 'test_api.py::TestUndefined::test_chainable_undefined' #( 16 18 20 ) 'An undefined value has attributes for programs in Python, such as _undefined_name.' )
	     #( 'test_ext.py::TestExtensions::test_debug' #( 2 ) 'The debug tag writes one name on each line, and functions without their address in memory.' )
	     #( 'test_ext.py::TestAutoEscape::test_volatile_scoping' #( 2 3 ) 'The sandbox is always on, so no template reads __class__.' )
	     #( 'test_filters.py::TestFilter::test_int_special_method' #( 2 ) 'An object of the program has no __int__.' )
	     #( 'test_filters.py::TestFilter::test_random' #( 2 3 4 5 6 7 8 9 10 11 ) 'The numbers are random.' ) )
]

{ #category : 'instance creation' }
JinjaComparison class >> on: aCollection [

	^ self new setCases: (aCollection collect: [ :each | JinjaCase on: each ])
]

{ #category : 'accessing' }
JinjaComparison class >> reasonFor: aCase difference: aString [
	"Answer why the case may have another result here, or nil."

	(aString includesSubstring: 'got NotImplementedError') ifTrue: [ ^ 'Complex numbers and bytes are refused by name.' ].
	(aString includesSubstring: 'got MemoryError') ifTrue: [ ^ 'The size of a value is limited.' ].
	((aString includesSubstring: 'got an unexpected keyword argument') and: [ aString includesSubstring: 'found.)' ]) ifTrue: [
		^ 'Jinja has the wrong error for a missing filter with keywords in a condition.' ].
	^ self knownDifferences
		  detect: [ :each | each first = aCase test and: [ each second includes: aCase number ] ]
		  ifFound: [ :each | each third ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
JinjaComparison >> cases [

	^ cases
]

{ #category : 'accessing' }
JinjaComparison >> differences [
	"Answer an association from each case with another result to what is different."

	^ differences
]

{ #category : 'accessing' }
JinjaComparison >> known [
	"Answer an association from each case that is different on purpose to the reason."

	^ known
]

{ #category : 'reporting' }
JinjaComparison >> report [

	^ String streamContents: [ :stream |
			  stream
				  print: cases size;
				  nextPutAll: ' cases, ';
				  print: known size;
				  nextPutAll: ' different on purpose, ';
				  print: differences size;
				  nextPutAll: ' different'.
			  differences do: [ :each |
					  stream
						  lf;
						  nextPutAll: each key test;
						  nextPutAll: ' ';
						  print: each key number;
						  lf;
						  nextPutAll: '    ';
						  print: each key source;
						  lf;
						  nextPutAll: '    ';
						  nextPutAll: each value ] ]
]

{ #category : 'running' }
JinjaComparison >> run [

	cases do: [ :each |
			each difference ifNotNil: [ :text |
					(self class reasonFor: each difference: text)
						ifNil: [ differences add: each -> text ]
						ifNotNil: [ :reason | known add: each -> reason ] ] ]
]

{ #category : 'initialization' }
JinjaComparison >> setCases: aCollection [

	cases := aCollection.
	differences := OrderedCollection new.
	known := OrderedCollection new
]
