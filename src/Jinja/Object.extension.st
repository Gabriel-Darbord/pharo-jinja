Extension { #name : 'Object' }

{ #category : '*Jinja' }
Object >> asJinjaValue [
	"Answer the object that a template sees instead of me. A class of a program can answer a dictionary, for example."

	^ self
]

{ #category : '*Jinja' }
Object >> isJinjaNamespace [

	^ false
]

{ #category : '*Jinja' }
Object >> isJinjaTemplate [

	^ false
]

{ #category : '*Jinja' }
Object >> jinjaType [
	"Answer the type that knows what Python does with me."

	^ JinjaForeignType instance
]
