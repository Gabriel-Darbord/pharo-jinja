"
I test the filters.
"
Class {
	#name : 'JinjaFilterTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Filters',
	#package : 'Jinja-Tests',
	#tag : 'Filters'
}

{ #category : 'tests' }
JinjaFilterTest >> testAttr [

	self assertExpressions: #( '{"a": 1} | attr("a") is defined' 'False' '"x" | attr("upper") is defined'
	   'True' )
]

{ #category : 'tests' }
JinjaFilterTest >> testBatchAndSlice [

	self assertExpressions:
		#( 'range(7) | batch(3) | list' '[[0, 1, 2], [3, 4, 5], [6]]' 'range(5) | batch(3, "-") | list'
		   '[[0, 1, 2], [3, 4, ''-'']]' 'range(7) | slice(3) | list' '[[0, 1, 2], [3, 4], [5, 6]]' 'range(4) | slice(3, "-") | list'
		   '[[0, 1], [2, ''-''], [3, ''-'']]' )
]

{ #category : 'tests' }
JinjaFilterTest >> testDefault [

	self assertExpressions:
		#( 'missing | default("d")' 'd' 'none | default("d")' 'None' '"" | default("d", true)' 'd' 'missing | d' '' )
]

{ #category : 'tests' }
JinjaFilterTest >> testDictsort [

	self assertExpressions: #( '{"b": 1, "A": 3} | dictsort' '[(''A'', 3), (''b'', 1)]' '{"b": 1, "A": 3} | dictsort(true)'
		   '[(''A'', 3), (''b'', 1)]' '{"b": 1, "A": 3} | dictsort(false, "value")' '[(''b'', 1), (''A'', 3)]'
		   '{"b": 1, "a": 3} | dictsort(reverse=true)' '[(''b'', 1), (''a'', 3)]' ).
	self assertExpressionsFail:
		#( #( '{} | dictsort(by="nope")' 'FilterArgumentError' 'You can only sort by either "key" or "value"' ) )
]

{ #category : 'tests' }
JinjaFilterTest >> testFirstLastMinMax [

	self assertExpressions:
		#( '[3, 1, 2] | first' '3' '[3, 1, 2] | last' '2' '[3, 1, 2] | min ~ [3, 1, 2] | max' '13' '["b", "A", "c"] | min'
		   'A' '["b", "A", "c"] | min(case_sensitive=true)' 'A' '[] | max | default("none")' 'none' )
]

{ #category : 'tests' }
JinjaFilterTest >> testGroupIsATuple [
	"What `groupby` makes is compared, joined and used as any tuple."

	| groups |
	groups := '([{"c": 1}] | groupby("c"))'.
	self assertExpressions: {
			(groups , '[0] == (1, [{"c": 1}])').
			'True'.
			('(1, [{"c": 1}]) in ' , groups).
			'True'.
			(groups , '[0] == [1, [{"c": 1}]]').
			'False'.
			('(2,) > ' , groups , '[0]').
			'True'.
			('(' , groups , ' + [(2,), (0,)]) | sort').
			'[(0,), (1, [{''c'': 1}]), (2,)]'.
			('(3,) + ' , groups , '[0]').
			'(3, 1, [{''c'': 1}])'.
			('(' , groups , '[0] + (3,)).grouper is defined').
			'False'.
			('"%s %s" % ' , groups , '[0]').
			'1 [{''c'': 1}]'.
			'"ab".startswith(([{"c": "a"}] | groupby("c"))[0])'.
			'True' }
]

{ #category : 'tests' }
JinjaFilterTest >> testGroupby [

	self assertExpressions: #( '[{"c": "x", "n": 1}, {"c": "y", "n": 2}, {"c": "x", "n": 3}] | groupby("c")'
		   '[(''x'', [{''c'': ''x'', ''n'': 1}, {''c'': ''x'', ''n'': 3}]), (''y'', [{''c'': ''y'', ''n'': 2}])]'
		   '([{"c": "x", "n": 1}, {"c": "X", "n": 2}] | groupby("c"))[0].list | length'
		   '2' '[{"c": "b"}, {}] | groupby("c", default="a") | map(attribute="grouper") | list'
		   '[''a'', ''b'']' )
]

{ #category : 'tests' }
JinjaFilterTest >> testJoin [

	self assertExpressions:
		#( '[1, 2, 3] | join' '123' '[1, 2, 3] | join(", ")' '1, 2, 3' '[{"n": "a"}, {"n": "b"}] | join("-", attribute="n")'
		   'a-b' )
]

{ #category : 'tests' }
JinjaFilterTest >> testListLengthItems [

	self assertExpressions:
		#( '"abc" | list' '[''a'', ''b'', ''c'']' '{"a": 1} | items | list' '[(''a'', 1)]' 'missing | items | list'
		   '[]' '"abc" | length ~ [1] | count' '31' '[1, 2] | random in [1, 2]' 'True' ).
	self assertExpressionsFail: #( #( '5 | length' 'TypeError' 'object of type ''int'' has no len()' ) )
]

{ #category : 'tests' }
JinjaFilterTest >> testMap [

	self assertExpressions:
		#( '["a", "b"] | map("upper") | list' '[''A'', ''B'']' '[{"a": 1}, {}] | map(attribute="a", default="?") | list'
		   '[1, ''?'']' '["a-b", "c"] | map("replace", "-", "+") | join(" ")' 'a+b c' '[{"a": {"b": 5}}] | map(attribute="a.b") | list'
		   '[5]' ).
	self assertExpressionsFail: #( #( '[1] | map | list' 'FilterArgumentError' 'map requires a filter argument' ) )
]

{ #category : 'tests' }
JinjaFilterTest >> testNumbers [

	self assertExpressions: #( '-3 | abs' '3' '"3.7" | int ~ " " ~ "x" | int(7) ~ " " ~ "ff" | int(base=16)'
		   '3 7 255' '"1.5" | float ~ " " ~ "x" | float(2.5)' '1.5 2.5' '1000000 | filesizeformat' '1.0 MB' '1048576 | filesizeformat(true)'
		   '1.0 MiB' '1 | filesizeformat' '1 Byte' '[1, 2, 3.5] | sum' '6.5' ).
	self assertExpressionsFail: #( #( '["a", "b"] | sum' 'TypeError' 'unsupported operand type(s) for +: ''int'' and ''str''' ) )
]

{ #category : 'tests' }
JinjaFilterTest >> testPprint [

	self assertExpressions: #( '{"b": 1, "a": "x"} | pprint' '{''a'': ''x'', ''b'': 1}' )
]

{ #category : 'tests' }
JinjaFilterTest >> testSelect [

	self assertExpressions:
		#( 'range(6) | select("odd") | list' '[1, 3, 5]' 'range(6) | reject("odd") | list' '[0, 2, 4]' '[0, 1, "", "a"] | select | list'
		   '[1, ''a'']' '[{"a": 1}, {"a": 2}] | selectattr("a", "gt", 1) | list'
		   '[{''a'': 2}]' '[{"a": 1}, {"b": 2}] | rejectattr("a", "defined") | list'
		   '[{''b'': 2}]' ).
	self assertExpressionsFail: #( #( '[1] | select("nope") | list' 'TemplateRuntimeError' 'No test named ''nope''.' ) )
]

{ #category : 'tests' }
JinjaFilterTest >> testSort [

	self assertExpressions:
		#( '[3, 1, 2] | sort' '[1, 2, 3]' '[3, 1, 2] | sort(reverse=true)' '[3, 2, 1]' '["b", "A", "c"] | sort' '[''A'', ''b'', ''c'']'
		   '["b", "A", "c"] | sort(case_sensitive=true)' '[''A'', ''b'', ''c'']' '[{"a": 2, "b": 1}, {"a": 1, "b": 2}] | sort(attribute="a")'
		   '[{''a'': 1, ''b'': 2}, {''a'': 2, ''b'': 1}]' '[{"a": 1, "b": 2}, {"a": 1, "b": 1}] | sort(attribute="a,b")'
		   '[{''a'': 1, ''b'': 1}, {''a'': 1, ''b'': 2}]' ).
	self assertExpressionsFail:
		#( #( '[1, "a"] | sort' 'TypeError' '''<'' not supported between instances of ''str'' and ''int''' ) )
]

{ #category : 'tests' }
JinjaFilterTest >> testSortComparesAsPython [
	"Which error comes first, and where `nan` goes, depend on what is compared with what."

	self assertExpressions:
		#( '[2, 3, 1, 1, 2] | sort' '[1, 1, 2, 2, 3]' '[3, 2, 2, 1, 5, 4] | sort(reverse=true)'
		   '[5, 4, 3, 2, 2, 1]' ).
	self assertExpressionsFail: #( #( '[true, 1000.0, [][0], 7, "a"] | sort' 'UndefinedError' 'list object has no element 0' )
		   #( '[true, 1000.0, [][0], 7, "a"] | sort(true)' 'TypeError' '''<'' not supported between instances of ''int'' and ''str''' ) )
]

{ #category : 'tests' }
JinjaFilterTest >> testStriptags [

	self assertExpressions: #( '"<p>a <b>b</b>\n &amp; c</p><!-- x -->" | striptags'
	   'a b & c' )
]

{ #category : 'tests' }
JinjaFilterTest >> testText [

	self assertExpressions:
		#( '"hello wORLD" | capitalize' 'Hello world' '"hello-big world" | title' 'Hello-Big World' '"Ab" | upper ~ "Ab" | lower'
		   'ABab' '" a " | trim' 'a' '"--a-" | trim("-")' 'a' '"a" | center(5) ~ "|"' '  a  |' '"a b  c" | wordcount'
		   '3' '"abcabc" | replace("b", "X", 1)' 'aXcabc' '"a\nb" | indent | replace("\n", "/")' 'a/    b' '"a\nb" | indent(2, true) | replace("\n", "/")'
		   '  a/  b' '"%s-%s" | format(1, 2)' '1-2' '"abc" | reverse' 'cba' '12 | string ~ "|"' '12|' )
]

{ #category : 'tests' }
JinjaFilterTest >> testTojson [

	self assertExpressions:
		#( '{"b": 1, "a": [1.5, none, true, "x<y>&''"]} | tojson' '{"a": [1.5, null, true, "x\u003cy\u003e\u0026\u0027"], "b": 1}'
		   '[1, {"a": 2}] | tojson(indent=2) | replace("\n", "/")' '[/  1,/  {/    "a": 2/  }/]' '"\u00e9" | tojson' '"\u00e9"' )
]

{ #category : 'tests' }
JinjaFilterTest >> testTruncate [

	self assertExpressions:
		#( '"foo bar baz qux" | truncate(9)' 'foo...' '"foo bar baz qux" | truncate(9, true)' 'foo ba...' '"foo bar baz qux" | truncate(11)'
		   'foo bar baz qux' '"foo bar baz qux" | truncate(11, false, "")' 'foo bar baz qux' '"foo bar" | truncate(5, true, "..", 0)'
		   'foo..' )
]

{ #category : 'tests' }
JinjaFilterTest >> testUnique [

	self assertExpressions:
		#( '[1, 2, 1, 3] | unique | list' '[1, 2, 3]' '["a", "A", "b"] | unique | list' '[''a'', ''b'']' '["a", "A", "b"] | unique(case_sensitive=true) | list'
		   '[''a'', ''A'', ''b'']' )
]

{ #category : 'tests' }
JinjaFilterTest >> testUrlencode [

	self assertExpressions:
		#( '"a b/c?d=\u00e9" | urlencode' 'a%20b/c%3Fd%3D%C3%A9' '{"a": 1, "b c": "&"} | urlencode' 'a=1&b+c=%26' '[("x", 1), ("y", "/")] | urlencode'
		   'x=1&y=%2F' )
]

{ #category : 'tests' }
JinjaFilterTest >> testUrlize [

	self assertExpressions:
		#( '"see http://example.com/a, ok" | urlize' 'see <a href="http://example.com/a" rel="noopener">http://example.com/a</a>, ok'
		   '"www.example.com and me@example.com" | urlize(12, true, "_blank")'
		   '<a href="https://www.example.com" rel="nofollow noopener" target="_blank">www.example....</a> and <a href="mailto:me@example.com">me@example.com</a>' )
]

{ #category : 'tests' }
JinjaFilterTest >> testUrlizeLooksAtTheLimitForAnAddress [

	self assertExpressions: #( '"no address" | urlize("_blank")' 'no address' ).
	self assertExpressionsFail:
		#( #( '"www.example.com" | urlize("_blank")' 'TypeError' '''>'' not supported between instances of ''int'' and ''str''' ) )
]

{ #category : 'tests' }
JinjaFilterTest >> testWordwrap [

	self assertExpressions:
		#( '("Hello there world" | wordwrap(6)).split("\n")' '[''Hello'', ''there'', ''world'']' '("abcdefgh ij" | wordwrap(4)).split("\n")'
		   '[''abcd'', ''efgh'', ''ij'']' '("abcdefgh ij" | wordwrap(4, false)).split("\n")'
		   '[''abcdefgh'', ''ij'']' '"a b c" | wordwrap(3, wrapstring="|")' 'a b|c' )
]

{ #category : 'tests' }
JinjaFilterTest >> testWordwrapWithOtherValues [
	"A width can be a float while no word has to be cut, and only `true` itself ends a line after a hyphen."

	self assertExpressions:
		#( '"ab cd" | wordwrap(2.5, wrapstring="/")' 'ab/cd' '"abc d" | wordwrap(2.5, false, "/")' 'abc/d' '"x ab-cd" | wordwrap(5, true, "/", 1)'
		   'x/ab-cd' '"x ab-cd" | wordwrap(5, true, "/")' 'x ab-/cd' '"" | wordwrap("x")' '' ).
	self assertExpressionsFail:
		#( #( '"abc" | wordwrap(2.5)' 'TypeError' 'slice indices must be integers or None or have an __index__ method' )
		   #( '"abc" | wordwrap("x")' 'TypeError' '''<='' not supported between instances of ''str'' and ''int''' )
		   #( '"abc" | wordwrap(-1)' 'ValueError' 'invalid width -1 (must be > 0)' ) )
]

{ #category : 'tests' }
JinjaFilterTest >> testXmlattr [

	self assertExpressions: #( '{"class": "a", "id": none, "title": "x \"y\""} | xmlattr'
		   ' class="a" title="x &#34;y&#34;"' '{"a": 1} | xmlattr(false)' 'a="1"' ).
	self assertExpressionsFail: #( #( '{"a b": 1} | xmlattr' 'ValueError' 'Invalid character in attribute name: ''a b''' ) )
]
