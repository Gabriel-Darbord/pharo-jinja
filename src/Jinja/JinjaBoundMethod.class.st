"
I am a method together with the value it is for: `text.upper` before the parentheses. `owner` is who implements it, the type of the value or the value itself.
"
Class {
	#name : 'JinjaBoundMethod',
	#superclass : 'JinjaObject',
	#instVars : [
		'receiver',
		'owner',
		'member'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaBoundMethod class >> of: aMember owner: aTypeOrObject receiver: aValue [

	^ self new setMember: aMember owner: aTypeOrObject receiver: aValue
]

{ #category : 'template' }
JinjaBoundMethod >> call: arguments keywords: keywords in: aFrame [

	| values |
	values := member signature bind: arguments keywords: keywords for: member name.
	^ owner
		  perform: member
		  of: receiver
		  arguments: values
		  in: aFrame
]

{ #category : 'template' }
JinjaBoundMethod >> equals: aValue in: aRun [

	^ aValue class == self class and: [ aValue receiver == receiver and: [ aValue member == member ] ]
]

{ #category : 'testing' }
JinjaBoundMethod >> isCallable [

	^ true
]

{ #category : 'accessing' }
JinjaBoundMethod >> member [

	^ member
]

{ #category : 'template' }
JinjaBoundMethod >> printTemplateOn: aStream in: aRun [

	aStream
		nextPutAll: '<built-in method ';
		nextPutAll: member name;
		nextPutAll: ' of ';
		nextPutAll: receiver jinjaType name;
		nextPutAll: ' object>'
]

{ #category : 'accessing' }
JinjaBoundMethod >> pythonName [

	^ 'builtin_function_or_method'
]

{ #category : 'accessing' }
JinjaBoundMethod >> receiver [

	^ receiver
]

{ #category : 'initialization' }
JinjaBoundMethod >> setMember: aMember owner: aTypeOrObject receiver: aValue [

	member := aMember.
	owner := aTypeOrObject.
	receiver := aValue
]
