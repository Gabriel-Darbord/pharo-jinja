"
I am the type of a JinjaGroup.
"
Class {
	#name : 'JinjaGroupType',
	#superclass : 'JinjaTupleType',
	#category : 'Jinja-Types',
	#package : 'Jinja',
	#tag : 'Types'
}

{ #category : 'accessing' }
JinjaGroupType >> describe: aValue [

	^ 'jinja2.filters._GroupTuple object'
]

{ #category : 'accessing' }
JinjaGroupType >> grouperOf: aValue [

	<jinjaAttribute: 'grouper'>
	^ aValue first
]

{ #category : 'accessing' }
JinjaGroupType >> listOf: aValue [

	<jinjaAttribute: 'list'>
	^ aValue second
]
