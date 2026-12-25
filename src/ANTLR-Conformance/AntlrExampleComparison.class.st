"
I parse the example files of grammars-v4 and compare what comes out with what the script ParseExamples.java wrote.

	AntlrExampleComparison new
		grammarsFolder: 'grammars-v4' asFileReference;
		expectedFolder: 'expected' asFileReference;
		runOn: Transcript
"
Class {
	#name : 'AntlrExampleComparison',
	#superclass : 'Object',
	#instVars : [
		'grammarsFolder',
		'expectedFolder',
		'output',
		'counts',
		'part',
		'parts',
		'timeLimit'
	],
	#category : 'ANTLR-Conformance-Examples',
	#package : 'ANTLR-Conformance',
	#tag : 'Examples'
}

{ #category : 'comparing' }
AntlrExampleComparison >> compare: aPath of: aFolder with: aGrammar [

	| expected |
	expected := aFolder expectedFor: aPath.
	expected failure ifNotNil: [ ^ counts add: #failedInJava ].
	[
		| lexer tokens lines errors index |
		lexer := aGrammar lexerOn: (aFolder exampleNamed: aPath).
		tokens := lexer tokens.
		lines := (tokens first: (expected tokens size min: tokens size)) collect: [ :each | AntlrExampleResult lineOf: each ].
		errors := lexer errors collect: [ :each | AntlrExampleResult lineOfError: each ].
		lines asArray = expected tokens asArray ifFalse: [
				index := (1 to: lines size) detect: [ :each | (lines at: each) ~= (expected tokens at: each) ] ifNone: [ 0 ].
				counts add: #tokens.
				^ self
					  report: 'tokens'
					  for: aFolder
					  example: aPath
					  details: (index = 0
							   ifTrue: [ 'fewer' ]
							   ifFalse: [ String streamContents: [ :stream | stream << (lines at: index) << ' / ' << (expected tokens at: index) ] ]) ].
		errors asArray = (expected errors select: [ :each | each includesSubstring: 'token recognition error' ]) asArray ifFalse: [
				counts add: #errors.
				^ self
					  report: 'errors'
					  for: aFolder
					  example: aPath
					  details:
					  (String streamContents: [ :stream | stream << errors size printString << ' / ' << expected errors size printString ]) ].
		counts add: #same ]
		on: Error
		do: [ :error |
				counts add: #crash.
				self
					report: 'crash'
					for: aFolder
					example: aPath
					details: (String streamContents: [ :stream |
							 stream << error class name << ' ' << error messageText asString << ' ' << error signalerContext printString ]) ]
]

{ #category : 'comparing' }
AntlrExampleComparison >> compareFolder: aFolder [

	| grammar |
	grammar := [ aFolder load ]
		           on: Error
		           do: [ :error |
				           counts add: #notLoaded withOccurrences: aFolder examples size.
				           ^ self
					             report: 'notLoaded'
					             for: aFolder
					             example: ''
					             details: error messageText ].
	aFolder examples do: [ :each | self compare: each of: aFolder with: grammar ]
]

{ #category : 'comparing' }
AntlrExampleComparison >> expectedFolder: aFolder [

	expectedFolder := aFolder asFileReference
]

{ #category : 'comparing' }
AntlrExampleComparison >> folders [

	| files |
	files := (expectedFolder allChildrenMatching: 'folder.txt') sorted: [ :each | each pathString ] ascending.
	^ (part + 1 to: files size by: parts) collect: [ :index |
			  | expected |
			  expected := (files at: index) parent.
			  AntlrExampleFolder new
				  folder: (grammarsFolder resolve: (expected relativeTo: expectedFolder)) expected: expected;
				  yourself ]
]

{ #category : 'comparing' }
AntlrExampleComparison >> grammarsFolder: aFolder [

	grammarsFolder := aFolder asFileReference
]

{ #category : 'comparing' }
AntlrExampleComparison >> initialize [

	super initialize.
	counts := Bag new.
	part := 0.
	parts := 1.
	timeLimit := 120 seconds
]

{ #category : 'comparing' }
AntlrExampleComparison >> part: aNumber of: anotherNumber [
	"Take one folder of anotherNumber, from the one numbered aNumber. The first one has the number 0."

	part := aNumber.
	parts := anotherNumber
]

{ #category : 'comparing' }
AntlrExampleComparison >> report: aString for: aFolder example: aPath details: details [

	output
		<< aString;
		space;
		<< (aFolder folder relativeTo: grammarsFolder) pathString;
		space;
		<< aPath;
		space;
		<< details asString;
		lf;
		flush
]

{ #category : 'comparing' }
AntlrExampleComparison >> runOn: aStream [
	"Write a line for each example file that differs. Answer how many files there were of each outcome."

	output := aStream.
	self folders do: [ :each | each isLeftOut ifFalse: [ self compareFolder: each ] ].
	^ counts
]
