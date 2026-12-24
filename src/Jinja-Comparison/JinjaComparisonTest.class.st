"
I run the comparison with Python as tests, for the continuous integration. The environment variable JINJA_COMPARISON names the folder that comparison/references.sh of the repository has filled. Without it, my tests are skipped.
"
Class {
	#name : 'JinjaComparisonTest',
	#superclass : 'TestCase',
	#category : 'Jinja-Comparison',
	#package : 'Jinja-Comparison'
}

{ #category : 'private' }
JinjaComparisonTest >> check: aBlock [

	| comparison |
	comparison := JinjaChatComparison folder: self folder.
	aBlock value: comparison.
	self assert: comparison count > 0.
	self assert: comparison differences isEmpty description: [ comparison report ]
]

{ #category : 'running' }
JinjaComparisonTest >> compare: aFileName [
	"Every difference without a reason fails. The report has all of them."

	| comparison |
	comparison := JinjaComparison file: self folder / aFileName.
	self denyEmpty: comparison cases.
	comparison run.
	self assert: comparison differences isEmpty description: [ comparison report ]
]

{ #category : 'running' }
JinjaComparisonTest >> folder [

	^ (OSEnvironment current at: 'JINJA_COMPARISON' ifAbsent: [ self skip: 'JINJA_COMPARISON names no folder' ]) asFileReference
]

{ #category : 'running' }
JinjaComparisonTest >> runCaseManaged [
	"There is much to compare: no limit of time."

	^ self runCase
]

{ #category : 'tests' }
JinjaComparisonTest >> testChatTemplates [

	self check: [ :comparison | comparison run ]
]

{ #category : 'tests' }
JinjaComparisonTest >> testChatTokens [

	self check: [ :comparison | comparison runTokens ]
]

{ #category : 'tests' }
JinjaComparisonTest >> testJinjaTests [

	self compare: 'jinja-tests.json'
]

{ #category : 'tests' }
JinjaComparisonTest >> testRandomTemplates [

	self compare: 'random-templates.jsonl'
]
