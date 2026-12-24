"
I am a set of names that stand in the source of a template. As a `JinjaNameDictionary`, I use a hash that no template can know.

```smalltalk
(JinjaNameSet withAll: #('user' 'user')) size ""1""
```
"
Class {
	#name : 'JinjaNameSet',
	#superclass : 'PluggableSet',
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'initialization' }
JinjaNameSet >> initialize: aCapacity [

	super initialize: aCapacity.
	self hashBlock: [ :each | JinjaKeyTable hashOfName: each ]
]
