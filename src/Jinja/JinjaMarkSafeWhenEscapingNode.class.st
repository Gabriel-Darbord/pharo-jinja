"
I make a safe string of a value where the template escapes its output, and leave it as it is elsewhere. JinjaTranslations needs me: a translation is part of the template, and what is put into it is not.
"
Class {
	#name : 'JinjaMarkSafeWhenEscapingNode',
	#superclass : 'JinjaMarkSafeNode',
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'running' }
JinjaMarkSafeWhenEscapingNode >> valueIn: aFrame [

	^ aFrame escapes
		  ifTrue: [ super valueIn: aFrame ]
		  ifFalse: [ node valueIn: aFrame ]
]
