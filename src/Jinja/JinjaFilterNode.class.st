"
I am `value | name(arguments)`. My `node` is nil when I filter a block.
"
Class {
	#name : 'JinjaFilterNode',
	#superclass : 'JinjaLookupNode',
	#category : 'Jinja-Nodes',
	#package : 'Jinja',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JinjaFilterNode >> addRequirementsTo: aRequirements [

	aRequirements addFilter: name
]

{ #category : 'accessing' }
JinjaFilterNode >> directNodeClass [

	^ JinjaDirectFilterNode
]

{ #category : 'accessing' }
JinjaFilterNode >> kind [

	^ #filters
]

{ #category : 'accessing' }
JinjaFilterNode >> kindName [

	^ 'filter'
]
