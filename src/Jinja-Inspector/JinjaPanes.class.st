"
I make the panes that the inspector shows for the objects of Jinja: a source with one line marked, a table, and the tree of a template. The methods with the pragma `inspectorPresentationOrder:title:` use me.

```smalltalk
| template pane |
template := JinjaTemplate fromString: 'Hello {{ name }}'.
pane := (JinjaPanes on: SpPresenter new) source: template source line: 1.
pane text.
	""'Hello {{ name }}'""
```
"
Class {
	#name : 'JinjaPanes',
	#superclass : 'Object',
	#instVars : [
		'builder'
	],
	#category : 'Jinja-Inspector',
	#package : 'Jinja-Inspector'
}

{ #category : 'instance creation' }
JinjaPanes class >> on: aBuilder [

	^ self new setBuilder: aBuilder
]

{ #category : 'private' }
JinjaPanes >> intervalOfLine: aNumber in: aString [
	"Answer where the line stands, without its end."

	| start end |
	start := 1.
	aNumber - 1 timesRepeat: [ start := (aString indexOf: Character lf startingAt: start ifAbsent: [ aString size ]) + 1 ].
	end := aString indexOf: Character lf startingAt: start ifAbsent: [ aString size + 1 ].
	^ start to: end - 1
]

{ #category : 'private' }
JinjaPanes >> nameOf: aNode [
	"The class without what all names have."

	^ (aNode class name withoutPrefix: 'Jinja') withoutSuffix: 'Node'
]

{ #category : 'initialization' }
JinjaPanes >> setBuilder: aBuilder [

	builder := aBuilder
]

{ #category : 'panes' }
JinjaPanes >> source: aString line: aNumberOrNil [
	"Show the source of a template, with a line marked when there is one. A pane can only scroll to it once it is on the screen."

	| pane interval |
	pane := self text: aString.
	aNumberOrNil ifNil: [ ^ pane ].
	interval := self intervalOfLine: aNumberOrNil in: aString.
	^ pane
		  addTextSegmentDecoration: (SpTextPresenterDecorator forHighlight
				   interval: (interval first to: interval last + 1);
				   yourself);
		  selectionInterval: interval;
		  whenDisplayDo: [ pane scrollValue: 0 @ (aNumberOrNil - 1 / aString lines size) asFloat ];
		  yourself
]

{ #category : 'panes' }
JinjaPanes >> table: rows columns: titles [
	"Each row is an array with a text for each column."

	| table |
	table := builder newTable.
	titles withIndexDo: [ :title :index | table addColumn: (SpStringTableColumn title: title evaluated: [ :row | row at: index ]) ].
	^ table
		  addStyle: 'stList';
		  items: rows;
		  yourself
]

{ #category : 'panes' }
JinjaPanes >> text: aString [

	^ builder newCode
		  withoutSyntaxHighlight;
		  withLineNumbers;
		  text: aString;
		  beNotEditable;
		  yourself
]

{ #category : 'private' }
JinjaPanes >> textOf: aNode in: aString [

	| end |
	end := aString indexOf: Character lf startingAt: aNode position ifAbsent: [ aString size + 1 ].
	^ (aString copyFrom: aNode position to: end - 1) truncateWithElipsisTo: 60
]

{ #category : 'panes' }
JinjaPanes >> treeOf: aTemplate [
	"Show the parts of the template, each one with its line and the text that starts there."

	| source |
	source := aTemplate source.
	^ builder newTreeTable
		  addStyle: 'stTree';
		  addColumn: (SpStringTableColumn title: 'Part' evaluated: [ :node | self nameOf: node ]);
		  addColumn: (SpStringTableColumn title: 'Line' evaluated: [ :node | node lineNumber printString ]);
		  addColumn: (SpStringTableColumn title: 'Text' evaluated: [ :node | self textOf: node in: source ]);
		  children: [ :node | Array streamContents: [ :stream | node childrenDo: [ :each | stream nextPut: each ] ] ];
		  roots: aTemplate node body;
		  yourself
]
