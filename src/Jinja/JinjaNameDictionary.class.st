"
I am a dictionary whose keys are names that stand in the source of a template. Somebody could choose these names so that they have the same hash in Pharo, and a source of some hundred thousand characters would take minutes. So I use a hash that no template can know.

```smalltalk
JinjaNameDictionary new
	at: 'user' put: 1;
	at: #user ""1""
```
"
Class {
	#name : 'JinjaNameDictionary',
	#superclass : 'OrderedDictionary',
	#category : 'Jinja-Binding',
	#package : 'Jinja',
	#tag : 'Binding'
}

{ #category : 'initialization' }
JinjaNameDictionary >> initialize: aCapacity [

	super initialize: aCapacity.
	dictionary := PluggableDictionary new: aCapacity.
	dictionary hashBlock: [ :each | JinjaKeyTable hashOfName: each ]
]
