"
I leave the variable without a value, because the scope sets it before it can have one.
"
Class {
	#name : 'JinjaEmptyLoad',
	#superclass : 'JinjaLoad',
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'running' }
JinjaEmptyLoad >> loadIn: aFrame [

	aFrame at: index put: JinjaMissing
]
