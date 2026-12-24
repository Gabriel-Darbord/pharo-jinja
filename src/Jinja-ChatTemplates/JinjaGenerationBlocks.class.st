"
I add the tag `generation`. A chat template puts it around what the model writes itself. See `JinjaConversation>>generatedIntervals`.
"
Class {
	#name : 'JinjaGenerationBlocks',
	#superclass : 'JinjaExtension',
	#category : 'Jinja-ChatTemplates-Language',
	#package : 'Jinja-ChatTemplates',
	#tag : 'Language'
}

{ #category : 'parsing' }
JinjaGenerationBlocks >> parse: aParser [

	| node |
	node := JinjaGenerationNode at: aParser advance.
	node
		arguments: #(  );
		defaults: #(  ).
	^ node body: (aParser parseBodyTo: 'endgeneration')
]

{ #category : 'accessing' }
JinjaGenerationBlocks >> tags [

	^ #( 'generation' )
]
