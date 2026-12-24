"
I tell what a template needs before it can be rendered: the variables that it reads, the other templates that it names, and the filters, tests and functions that it uses. Nothing is rendered to know this.

```smalltalk
| requirements |
requirements := (JinjaTemplate fromString: '{% include ""head.html"" %}{{ title | upper }}{% for row in range(size) %}{{ row }}{% endfor %}') requirements.
requirements variables.
	""#('size' 'title')""
requirements templates.
	""#('head.html')""
requirements filters.
	""#('upper')""
requirements functions
	""#('range')""
```

A variable is listed even when the template also tests whether it is defined. The variables of the other templates are not listed: ask these templates.
"
Class {
	#name : 'JinjaRequirements',
	#superclass : 'Object',
	#instVars : [
		'template',
		'templates',
		'filters',
		'tests',
		'hasComputedTemplates'
	],
	#category : 'Jinja-Running',
	#package : 'Jinja',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JinjaRequirements class >> of: aTemplate [

	^ self new setTemplate: aTemplate
]

{ #category : 'adding' }
JinjaRequirements >> addFilter: aString [

	filters add: aString
]

{ #category : 'adding' }
JinjaRequirements >> addTemplate: aString [

	templates add: aString
]

{ #category : 'adding' }
JinjaRequirements >> addTest: aString [

	tests add: aString
]

{ #category : 'accessing' }
JinjaRequirements >> filters [

	^ filters sorted: [ :a :b | a <= b ]
]

{ #category : 'accessing' }
JinjaRequirements >> functions [
	"Answer the names of the environment that the template reads."

	^ (template neededNames select: [ :each | self globals includesKey: each ]) sorted: [ :a :b | a <= b ]
]

{ #category : 'private' }
JinjaRequirements >> globals [

	^ template environment globals
]

{ #category : 'testing' }
JinjaRequirements >> hasComputedTemplates [
	"Answer whether the name of another template is only known while this one is rendered."

	^ hasComputedTemplates
]

{ #category : 'adding' }
JinjaRequirements >> noteComputedTemplate [

	hasComputedTemplates := true
]

{ #category : 'initialization' }
JinjaRequirements >> setTemplate: aTemplate [

	template := aTemplate.
	templates := JinjaNameSet new.
	filters := JinjaNameSet new.
	tests := JinjaNameSet new.
	hasComputedTemplates := false.
	template node allNodesDo: [ :each | each addRequirementsTo: self ]
]

{ #category : 'accessing' }
JinjaRequirements >> templates [
	"Answer the names of the other templates that stand in the template."

	^ templates sorted: [ :a :b | a <= b ]
]

{ #category : 'accessing' }
JinjaRequirements >> tests [

	^ tests sorted: [ :a :b | a <= b ]
]

{ #category : 'accessing' }
JinjaRequirements >> variables [
	"Answer the names that the template reads and does not set itself, functions of the environment left out."

	^ (template neededNames reject: [ :each | self globals includesKey: each ]) sorted: [ :a :b | a <= b ]
]
