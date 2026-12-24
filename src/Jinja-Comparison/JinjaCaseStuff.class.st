"
I am an object of a program, for the tests of the sandbox: a template may send me #bar and no other message.
"
Class {
	#name : 'JinjaCaseStuff',
	#superclass : 'Object',
	#category : 'Jinja-Comparison',
	#package : 'Jinja-Comparison'
}

{ #category : 'accessing' }
JinjaCaseStuff >> bar [

	^ 23
]

{ #category : 'accessing' }
JinjaCaseStuff >> foo [

	^ 42
]
