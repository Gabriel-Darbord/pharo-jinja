"
I test the loaders.
"
Class {
	#name : 'JinjaLoaderTest',
	#superclass : 'JinjaTestCase',
	#category : 'Jinja-Tests-Templates',
	#package : 'Jinja-Tests',
	#tag : 'Templates'
}

{ #category : 'tests' }
JinjaLoaderTest >> testBlock [

	environment loader: (JinjaBlockLoader on: [ :name | name = 'none' ifFalse: [ 'I am ' , name ] ]).
	self assert: (environment templateNamed: 'a/b') render equals: 'I am a/b'.
	self should: [ environment templateNamed: 'none' ] raise: JinjaTemplateNotFound
]

{ #category : 'tests' }
JinjaLoaderTest >> testChangedFile [
	"A template is read again when its file has changed."

	| file template |
	file := FileSystem memory root / 'a'.
	file writeStreamDo: [ :stream | stream << 'old' ].
	environment loader: (JinjaFileLoader on: file parent).
	template := environment templateNamed: 'a'.
	self assert: (environment templateNamed: 'a') identicalTo: template.
	file writeStreamDo: [ :stream | stream << 'longer' ].
	self assert: (environment templateNamed: 'a') render equals: 'longer'
]

{ #category : 'tests' }
JinjaLoaderTest >> testChoice [

	| first second |
	first := JinjaDictionaryLoader on: { ('a' -> 'first') } asDictionary.
	second := JinjaDictionaryLoader on: {
			          ('a' -> 'second').
			          ('b' -> 'second') } asDictionary.
	environment loader: (JinjaChoiceLoader on: {
				 first.
				 second }).
	self assert: (environment templateNamed: 'a') render equals: 'first'.
	self assert: (environment templateNamed: 'b') render equals: 'second'.
	self assert: environment loader templateNames equals: #( 'a' 'b' ).
	self should: [ environment templateNamed: 'c' ] raise: JinjaTemplateNotFound
]

{ #category : 'tests' }
JinjaLoaderTest >> testDictionary [

	| loader |
	loader := JinjaDictionaryLoader on: {
			          ('b' -> 'B').
			          ('a' -> 'A{% include "b" %}') } asDictionary.
	environment loader: loader.
	self assert: (environment templateNamed: 'a') render equals: 'AB'.
	self assert: loader templateNames equals: #( 'a' 'b' ).
	self should: [ environment templateNamed: 'c' ] raise: JinjaTemplateNotFound
]

{ #category : 'tests' }
JinjaLoaderTest >> testFiles [

	| directory |
	directory := FileSystem memory root / 'templates'.
	(directory / 'web') ensureCreateDirectory.
	directory / 'web' / 'page.html' writeStreamDo: [ :stream | stream << '{{ "<" }}{% include "foot" %}' ].
	directory / 'foot' writeStreamDo: [ :stream | stream << 'foot' ].
	environment loader: (JinjaFileLoader on: directory).
	self assert: (environment templateNamed: 'web/page.html') render equals: '<foot'.
	self assert: environment loader templateNames equals: #( 'foot' 'web/page.html' )
]

{ #category : 'tests' }
JinjaLoaderTest >> testFilesOfSeveralDirectories [

	| root |
	root := FileSystem memory root.
	#( 'one' 'two' ) do: [ :each |
			(root / each) ensureCreateDirectory.
			root / each / 'a' writeStreamDo: [ :stream | stream << each ] ].
	root / 'two' / 'b' writeStreamDo: [ :stream | stream << 'b' ].
	environment loader: (JinjaFileLoader onAll: {
				 (root / 'one').
				 (root / 'two') }).
	self assert: (environment templateNamed: 'a') render equals: 'one'.
	self assert: (environment templateNamed: 'b') render equals: 'b'
]

{ #category : 'tests' }
JinjaLoaderTest >> testFilesOutsideOfTheDirectory [
	"A name never leads out of the directory."

	| root |
	root := FileSystem memory root.
	(root / 'templates') ensureCreateDirectory.
	root / 'secret' writeStreamDo: [ :stream | stream << 'secret' ].
	environment loader: (JinjaFileLoader on: root / 'templates').
	#( '../secret' 'a/../../secret' '/../secret' '..\secret' '' '/' '..' 'C:secret' ) do: [ :each |
		self should: [ environment templateNamed: each ] raise: JinjaTemplateNotFound ].
	self assert: '{% include "../secret" %}' fails: JinjaTemplateNotFound saying: '../secret'
]

{ #category : 'tests' }
JinjaLoaderTest >> testPrefix [

	environment loader:
		(JinjaPrefixLoader on: { ('mail' -> (JinjaDictionaryLoader on: { ('a' -> 'A') } asDictionary)) } asDictionary).
	self assert: (environment templateNamed: 'mail/a') render equals: 'A'.
	self assert: environment loader templateNames equals: #( 'mail/a' ).
	#( 'a' 'mail' 'mail/b' 'web/a' ) do: [ :each | self should: [ environment templateNamed: each ] raise: JinjaTemplateNotFound ]
]

{ #category : 'tests' }
JinjaLoaderTest >> testWithoutLoader [

	self should: [ environment templateNamed: 'a' ] raise: JinjaTypeError
]
