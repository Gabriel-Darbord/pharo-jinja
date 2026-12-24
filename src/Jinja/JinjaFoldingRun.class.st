"
I compute the constant parts of a template while it is prepared.

Jinja computes `{{ none[1:] }}` when it reads the template, and the result is undefined. When the same slice is computed while the template is rendered, for example in `{% set x = none[1:] %}`, it is an error. I am the first case.
"
Class {
	#name : 'JinjaFoldingRun',
	#superclass : 'JinjaRun',
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'initialization' }
JinjaFoldingRun >> reset [
	"All constants of a template share the time and the memory, so that many of them do not take longer than one."

	| end memory |
	end := deadline.
	memory := maximumMemory.
	super reset.
	end ifNil: [ ^ self ].
	deadline := end.
	maximumMemory := memory
]

{ #category : 'elements' }
JinjaFoldingRun >> slice: aValue from: start to: stop by: step [

	^ self
		  constantSlice: aValue
		  from: start
		  to: stop
		  by: step
]
