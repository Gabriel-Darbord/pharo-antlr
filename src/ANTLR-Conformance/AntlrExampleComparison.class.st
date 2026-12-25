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
		[
			self
				compare: expected
				with: (self parse: aPath of: aFolder with: aGrammar)
				for: aFolder
				example: aPath ] valueWithin: timeLimit onTimeout: [
				counts add: #tooSlow.
				self
					report: 'tooSlow'
					for: aFolder
					example: aPath
					details: timeLimit ] ]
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
AntlrExampleComparison >> compare: expected with: aResult for: aFolder example: aPath [

	(expected differenceTo: aResult) ifNil: [ counts add: #same ] ifNotNil: [ :difference |
			counts add: difference first asSymbol.
			self
				report: difference first
				for: aFolder
				example: aPath
				details: ('expected {1} but got {2}' format: difference allButFirst) ]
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

{ #category : 'initialization' }
AntlrExampleComparison >> initialize [

	super initialize.
	counts := Bag new.
	part := 0.
	parts := 1.
	timeLimit := 120 seconds
]

{ #category : 'comparing' }
AntlrExampleComparison >> parse: aPath of: aFolder with: aGrammar [

	| parser |
	parser := aGrammar parserOn: (aFolder exampleNamed: aPath).
	^ AntlrExampleResult new
		  parser: parser tree: (parser parse: aFolder start);
		  yourself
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
