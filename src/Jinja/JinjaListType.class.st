"
I am `list`. A template can change the lists that it makes itself, and only read the collections that the program gives it.
"
Class {
	#name : 'JinjaListType',
	#superclass : 'JinjaSequenceType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'operators' }
JinjaListType >> add: aValue with: anotherValue in: aRun [

	anotherValue jinjaType == self ifFalse: [ ^ JinjaMissing ].
	aRun checkSize: aValue size + anotherValue size.
	^ (JinjaList new: aValue size + anotherValue size)
		  addAll: aValue;
		  addAll: anotherValue;
		  yourself
]

{ #category : 'printing' }
JinjaListType >> brackets [

	^ '[]'
]

{ #category : 'testing' }
JinjaListType >> canRepeat: aValue in: aRun [

	^ aValue allSatisfy: [ :each |
			  | value |
			  aRun tick.
			  value := each asJinjaValue.
			  value jinjaType canRepeat: value in: aRun ]
]

{ #category : 'methods' }
JinjaListType >> clear: aList in: aRun [

	<jinjaMutator: 'clear' arguments: #(  )>
	aList removeAll.
	^ nil
]

{ #category : 'accessing' }
JinjaListType >> copyOf: aValue at: aRange [

	| list |
	list := JinjaList new: aRange size.
	aRange do: [ :each | list addLast: (aValue at: each + 1) ].
	^ list
]

{ #category : 'methods' }
JinjaListType >> copyOf: aValue in: aRun [

	<jinjaMethod: 'copy' arguments: #(  )>
	aRun checkSize: aValue size.
	^ JinjaList withAll: aValue
]

{ #category : 'methods' }
JinjaListType >> from: aList popAt: anIndex in: aRun [

	<jinjaMutator: 'pop' arguments: #( #( index -1 ) #/ )>
	| index |
	index := aRun integer: anIndex.
	aList ifEmpty: [ JinjaIndexError signal: 'pop from empty list' ].
	index < 0 ifTrue: [ index := index + aList size ].
	(index between: 0 and: aList size - 1) ifFalse: [ JinjaIndexError signal: 'pop index out of range' ].
	^ aList removeAt: index + 1
]

{ #category : 'methods' }
JinjaListType >> from: aList remove: anElement in: aRun [

	<jinjaMutator: 'remove' arguments: #( value #/ )>
	| index |
	index := self indexOf: anElement in: aList run: aRun.
	index = 0 ifTrue: [ JinjaValueError signal: 'list.remove(x): x not in list' ].
	aList removeAt: index.
	^ nil
]

{ #category : 'methods' }
JinjaListType >> in: aList insertAt: anIndex value: anElement in: aRun [

	<jinjaMutator: 'insert' arguments: #( index object #/ )>
	| range |
	aRun checkSize: aList size + 1.
	range := JinjaRange
		         of: aList size
		         from: (aRun integer: anIndex)
		         to: nil
		         by: 1.
	aList add: anElement beforeIndex: range start + 1.
	^ nil
]

{ #category : 'testing' }
JinjaListType >> isJsonArray [

	^ true
]

{ #category : 'values' }
JinjaListType >> keyOf: aValue [

	self failUnhashable: aValue
]

{ #category : 'accessing' }
JinjaListType >> name [

	^ 'list'
]

{ #category : 'values' }
JinjaListType >> print: aValue on: aStream in: aRun [

	aRun
		printing: aValue
		on: aStream
		recursive: '[...]'
		do: [
				aStream nextPut: $[.
				self printElementsOf: aValue on: aStream in: aRun.
				aStream nextPut: $] ]
]

{ #category : 'operators' }
JinjaListType >> repeat: aValue times: anInteger [

	| list |
	list := JinjaList new: aValue size * anInteger.
	anInteger timesRepeat: [ list addAll: aValue ].
	^ list
]

{ #category : 'methods' }
JinjaListType >> reverse: aList in: aRun [

	<jinjaMutator: 'reverse' arguments: #(  )>
	| elements |
	elements := aList reversed.
	aList removeAll.
	aList addAll: elements.
	^ nil
]

{ #category : 'accessing' }
JinjaListType >> reverseIteratorNameOf: aValue [

	^ 'list_reverseiterator'
]

{ #category : 'methods' }
JinjaListType >> sort: aList by: aFunction reversed: aBoolean in: aRun [

	<jinjaMutator: 'sort' arguments: #( #( key nil ) #( reverse false ) )>
	| sorted |
	sorted := aRun
		          sort: aList asArray
		          by: (aFunction ifNotNil: [ [ :each | aRun call: aFunction with: { each } ] ])
		          reversed: (aRun isTrue: aBoolean).
	aList removeAll.
	aList addAll: sorted.
	^ nil
]

{ #category : 'methods' }
JinjaListType >> to: aList append: anElement in: aRun [

	<jinjaMutator: 'append' arguments: #( object #/ )>
	aRun checkSize: aList size + 1.
	aList addLast: anElement.
	^ nil
]

{ #category : 'methods' }
JinjaListType >> to: aList extend: aValue in: aRun [

	<jinjaMutator: 'extend' arguments: #( iterable #/ )>
	| elements |
	elements := aRun arrayFrom: aValue.
	aRun checkSize: aList size + elements size.
	aList addAll: elements.
	^ nil
]
