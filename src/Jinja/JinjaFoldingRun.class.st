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

{ #category : 'elements' }
JinjaFoldingRun >> slice: aValue from: start to: stop by: step [

	^ self
		  constantSlice: aValue
		  from: start
		  to: stop
		  by: step
]
