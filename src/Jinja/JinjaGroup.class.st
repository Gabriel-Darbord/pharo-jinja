"
I am a tuple of what a group has in common and the list of its elements, as the filter `groupby` makes it. A template can also read me by the names `grouper` and `list`.
"
Class {
	#name : 'JinjaGroup',
	#superclass : 'JinjaTuple',
	#type : 'variable',
	#category : 'Jinja-Values',
	#package : 'Jinja',
	#tag : 'Values'
}

{ #category : 'accessing' }
JinjaGroup >> jinjaType [

	^ JinjaGroupType instance
]

{ #category : 'private' }
JinjaGroup >> species [
	"What is made from me is a plain tuple."

	^ JinjaTuple
]
