"
I find the source of a template by its name. My subclasses look in files, in a dictionary, in a block, or in other loaders.
"
Class {
	#name : 'JinjaLoader',
	#superclass : 'Object',
	#category : 'Jinja-Loading',
	#package : 'Jinja',
	#tag : 'Loading'
}

{ #category : 'private' }
JinjaLoader >> failToFind: aString [

	^ JinjaTemplateNotFound signalName: aString
]

{ #category : 'accessing' }
JinjaLoader >> sourceNamed: aString [
	"Answer the JinjaSource of the template, or signal a JinjaTemplateNotFound."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JinjaLoader >> templateNames [
	"Answer the names of all my templates, sorted."

	JinjaUnsupportedError signal: 'this loader does not know the names of its templates'
]
