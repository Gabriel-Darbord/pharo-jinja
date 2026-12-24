"
I load the library.

- default: the library, chat templates and the panes for the inspector.
- Core: the templates alone.
- Chat: the templates and the chat templates.
- Tests: the default group and its tests.
- Comparison: what compares the library with Python, on files that a script makes.

Only the group Comparison needs something else than Pharo: pharo-tokenizers.

```smalltalk
Metacello new
	baseline: 'Jinja';
	repository: 'github://Gabriel-Darbord/pharo-jinja:main/src';
	load
```
"
Class {
	#name : 'BaselineOfJinja',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfJinja',
	#package : 'BaselineOfJinja'
}

{ #category : 'baselines' }
BaselineOfJinja >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec baseline: 'Tokenizers' with: [
					spec
						repository: 'github://Gabriel-Darbord/pharo-tokenizers:6e8a7f5eb6cce7bace4991806f9c0b0c370e9317/src';
						loads: #( 'Core' ) ].
			spec
				package: 'Jinja';
				package: 'Jinja-ChatTemplates' with: [ spec requires: #( 'Jinja' ) ];
				package: 'Jinja-Inspector' with: [ spec requires: #( 'Jinja-ChatTemplates' ) ];
				package: 'Jinja-Tests' with: [ spec requires: #( 'Jinja-Inspector' ) ];
				package: 'Jinja-Comparison' with: [ spec requires: #( 'Jinja-ChatTemplates' 'Tokenizers' ) ].
			spec
				group: 'default' with: #( 'Core' 'Chat' 'Inspector' );
				group: 'Core' with: #( 'Jinja' );
				group: 'Chat' with: #( 'Core' 'Jinja-ChatTemplates' );
				group: 'Inspector' with: #( 'Chat' 'Jinja-Inspector' );
				group: 'Tests' with: #( 'default' 'Jinja-Tests' );
				group: 'Comparison' with: #( 'default' 'Jinja-Comparison' ).
			spec postLoadDoIt: #resetEnvironments ]
]

{ #category : 'actions' }
BaselineOfJinja >> resetEnvironments [
	"The library keeps what it has read from the pragmas of its methods. After an update these can be others."

	self class environment at: #JinjaEnvironment ifPresent: [ :class | class reset ]
]
