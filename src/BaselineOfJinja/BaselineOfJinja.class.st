"
I load the library.

- default: the library, chat templates and the panes for the inspector.
- Core: the templates alone.
- Chat: the templates and the chat templates.
- Tests: the default group and its tests.
- Comparison: what compares the library with Python, on files that a script makes.

No group needs anything but Pharo.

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
			spec
				package: 'Jinja';
				package: 'Jinja-Tests' with: [ spec requires: #( 'Jinja' ) ];
				package: 'Jinja-Comparison' with: [ spec requires: #( 'Jinja' ) ].
			spec
				group: 'default' with: #( 'Core' );
				group: 'Core' with: #( 'Jinja' );
				group: 'Tests' with: #( 'default' 'Jinja-Tests' );
				group: 'Comparison' with: #( 'default' 'Jinja-Comparison' ).
			spec postLoadDoIt: #resetEnvironments ]
]

{ #category : 'actions' }
BaselineOfJinja >> resetEnvironments [
	"The library keeps what it has read from the pragmas of its methods. After an update these can be others."

	self class environment at: #JinjaEnvironment ifPresent: [ :class | class reset ]
]
