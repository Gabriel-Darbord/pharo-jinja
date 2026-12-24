Extension { #name : 'JinjaBuiltin' }

{ #category : '*Jinja-Inspector' }
JinjaBuiltin >> inspectionParameters [

	^ ', ' join: signature names
]
