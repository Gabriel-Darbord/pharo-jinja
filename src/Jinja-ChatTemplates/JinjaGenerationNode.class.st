"
I am `{% generation %} and {% endgeneration %}`. I write my body, and tell the rendering where it stands in the whole text.
"
Class {
	#name : 'JinjaGenerationNode',
	#superclass : 'JinjaCallableNode',
	#category : 'Jinja-ChatTemplates-Language',
	#package : 'Jinja-ChatTemplates',
	#tag : 'Language'
}

{ #category : 'binding' }
JinjaGenerationNode >> analyzeIn: aSymbols [

	body do: [ :each | each gatherIn: aSymbols ]
]

{ #category : 'binding' }
JinjaGenerationNode >> bindIn: aScope [

	self bindBodyIn: aScope.
	^ { self }
]

{ #category : 'enumerating' }
JinjaGenerationNode >> childrenDo: aBlock [

	body do: aBlock
]

{ #category : 'binding' }
JinjaGenerationNode >> gatherIn: aSymbols [
	"What my body sets is not seen outside of it."

	
]

{ #category : 'running' }
JinjaGenerationNode >> runIn: aFrame [

	| run text |
	run := aFrame run.
	run lineNumber: lineNumber.
	text := (JinjaMacro of: self in: aFrame) call: #(  ) keywords: #(  ) in: aFrame.
	run
		mark: text as: #generation;
		writeValue: text.
	^ nil
]
