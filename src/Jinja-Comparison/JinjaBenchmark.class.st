"
I measure how long templates take. comparison/speed.py measures the same templates with Python.

	JinjaBenchmark new report

For each template, I answer the milliseconds to prepare it, and to render it once: the median of many times.
"
Class {
	#name : 'JinjaBenchmark',
	#superclass : 'Object',
	#category : 'Jinja-Comparison',
	#package : 'Jinja-Comparison'
}

{ #category : 'accessing' }
JinjaBenchmark >> cases [
	"What each case is, its template and its data."

	^ {
		  {
			  'a table of 1,000 rows of 10 numbers'.
			  self table.
			  { ('rows' -> self numberRows) } asDictionary }.
		  {
			  'the same with texts to escape'.
			  self table.
			  { ('rows' -> self textRows) } asDictionary }.
		  {
			  '1,000 people, with a macro and filters'.
			  self people.
			  { ('people' -> self persons) } asDictionary }.
		  {
			  'a loop that adds numbers'.
			  self sum.
			  Dictionary new } }
]

{ #category : 'measuring' }
JinjaBenchmark >> milliseconds: aBlock times: aNumber [
	"The median of some measures."

	| times |
	aBlock value.
	Smalltalk garbageCollect.
	times := (1 to: aNumber) collect: [ :time |
			         | start |
			         start := Time microsecondClockValue.
			         aBlock value.
			         Time microsecondClockValue - start ].
	^ (times sorted at: aNumber + 1 // 2) / 1000.0
]

{ #category : 'data' }
JinjaBenchmark >> numberRows [

	^ (0 to: 999) collect: [ :row | (0 to: 9) collect: [ :column | row * 10 + column ] ]
]

{ #category : 'templates' }
JinjaBenchmark >> people [

	^ String lf join: #( '{% macro field(name, value) %}<dt>{{ name }}</dt><dd>{{ value|default(''-'') }}</dd>{% endmacro -%}'
		     '{% for person in people if person.age > 20 %}<dl id="p{{ loop.index }}">'
		     '{{- field(''Name'', person.name|title) }}{{ field(''Age'', person.age + 1) }}{{ field(''Tags'', person.tags|join('', '')) -}}'
		     '</dl>{% if not loop.last %}<hr>{% endif %}' '{% endfor %}' )
]

{ #category : 'data' }
JinjaBenchmark >> persons [

	^ (0 to: 999) collect: [ :index |
			  OrderedDictionary newFrom: {
					  ('name' -> ('ada ' , index printString)).
					  ('age' -> (index \\ 60)).
					  ('tags' -> {
						   'a'.
						   'b'.
						   ('c' , index printString) }) } ]
]

{ #category : 'measuring' }
JinjaBenchmark >> report [

	^ String streamContents: [ :stream | self cases do: [ :case | self report: case on: stream ] separatedBy: [ stream lf ] ]
]

{ #category : 'measuring' }
JinjaBenchmark >> report: aCase on: aStream [

	| environment template preparing rendering |
	environment := JinjaEnvironment new.
	template := environment templateFromString: aCase second.
	preparing := self milliseconds: [ environment templateFromString: aCase second ] times: 50.
	rendering := self milliseconds: [ template render: aCase third ] times: 20.
	aStream << ('{1}: prepare {2}, render {3}' format: {
			 aCase first.
			 (preparing printShowingDecimalPlaces: 2).
			 (rendering printShowingDecimalPlaces: 2) })
]

{ #category : 'templates' }
JinjaBenchmark >> sum [

	^ '{% set ns = namespace(total=0) %}{% for i in range(10000) %}{% if i % 3 == 0 %}{% set ns.total = ns.total + i * 2 %}{% endif %}{% endfor %}{{ ns.total }}'
]

{ #category : 'templates' }
JinjaBenchmark >> table [

	^ String lf join: #( '<table>' '{% for row in rows %}  <tr class="{{ loop.cycle(''odd'', ''even'') }}">'
		     '{% for cell in row %}    <td>{{ cell }}</td>' '{% endfor %}  </tr>' '{% endfor %}</table>' )
]

{ #category : 'data' }
JinjaBenchmark >> textRows [

	^ (0 to: 999) collect: [ :row |
			  (0 to: 9) collect: [ :column |
					  '<{1} & {2}>' format: {
							  row.
							  column } ] ]
]
