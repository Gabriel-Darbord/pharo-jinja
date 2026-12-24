"
I am a string that is safe in HTML: a template writes me as I am, and escapes the other strings.

`on:` trusts the text, `escape:` makes a safe one of any text.

```smalltalk
| template |
template := JinjaTemplate fromString: '{{ text }}'.
template render: { 'text' -> '<br>' }. ""'&lt;br&gt;'""
template render: { 'text' -> (JinjaMarkup on: '<br>') }. ""'<br>'""
```
"
Class {
	#name : 'JinjaMarkup',
	#superclass : 'Object',
	#instVars : [
		'string'
	],
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JinjaMarkup class >> escape: aString [
	"The string is a text, in which `<` means nothing special."

	^ self on: (JinjaText escape: aString)
]

{ #category : 'instance creation' }
JinjaMarkup class >> on: aString [
	"The string is HTML already."

	^ self new setString: aString
]

{ #category : 'comparing' }
JinjaMarkup >> = anObject [

	^ self class == anObject class and: [ string = anObject string ]
]

{ #category : 'comparing' }
JinjaMarkup >> hash [

	^ string hash
]

{ #category : 'accessing' }
JinjaMarkup >> jinjaType [

	^ JinjaMarkupType instance
]

{ #category : 'printing' }
JinjaMarkup >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		nextPut: $(;
		print: string;
		nextPut: $)
]

{ #category : 'initialization' }
JinjaMarkup >> setString: aString [

	string := aString
]

{ #category : 'accessing' }
JinjaMarkup >> string [

	^ string
]
