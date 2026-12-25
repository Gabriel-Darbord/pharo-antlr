"
I measure how long the example files of grammars-v4 take, and how much memory. For each file I write a line of a Markdown table: the milliseconds to load the grammar, to parse the file the first time and to parse it again, then the megabytes of the grammar, of what it learnt, and of the tree.

	AntlrSpeedReport new
		grammarsFolder: 'grammars-v4' asFileReference;
		expectedFolder: 'expected' asFileReference;
		output: Transcript;
		measure: 'examples/select.sql' of: 'sql/snowflake'

Internal representation
	grammarsFolder: the clone of grammars-v4
	expectedFolder: what the script ParseExamples.java wrote. It says which grammars and which start rule to take.
	output: the stream to write to
"
Class {
	#name : 'AntlrSpeedReport',
	#superclass : 'Object',
	#instVars : [
		'grammarsFolder',
		'expectedFolder',
		'output'
	],
	#category : 'ANTLR-Conformance-Examples',
	#package : 'ANTLR-Conformance',
	#tag : 'Examples'
}

{ #category : 'accessing' }
AntlrSpeedReport >> expectedFolder: aFolder [

	expectedFolder := aFolder asFileReference
]

{ #category : 'accessing' }
AntlrSpeedReport >> grammarsFolder: aFolder [

	grammarsFolder := aFolder asFileReference
]

{ #category : 'measuring' }
AntlrSpeedReport >> measure: aFileName of: aFolderName [

	| folder text grammar run loading first again |
	folder := AntlrExampleFolder new
		          folder: grammarsFolder / aFolderName expected: expectedFolder / aFolderName;
		          yourself.
	text := folder exampleNamed: aFileName.
	loading := self timeOf: [ (grammar := folder load) parserOn: '' ].
	run := [ (grammar parserOn: text) parse: folder start ].
	first := self timeOf: run.
	again := (1 to: 5) collect: [ :each | self timeOf: run ].
	output << ('| {1} | {2} | {3} | {4} | ' format: {
			 aFolderName.
			 loading.
			 first.
			 again sort third }).
	self measureMemoryOf: text for: folder.
	output
		lf;
		flush
]

{ #category : 'measuring' }
AntlrSpeedReport >> measureMemoryOf: text for: aFolder [

	| before grammar loaded parser tree parsed learnt |
	before := self usedMemory.
	grammar := aFolder load.
	loaded := self usedMemory.
	parser := grammar parserOn: text.
	tree := parser parse: aFolder start.
	parsed := self usedMemory.
	tree := parser := nil.
	learnt := self usedMemory.
	output << ('{1} | {2} | {3} |' format: ({
			  (loaded - before).
			  (learnt - loaded).
			  (parsed - learnt) } collect: [ :each | (each / 1000000) rounded ])).
	^ grammar
]

{ #category : 'accessing' }
AntlrSpeedReport >> output: aStream [

	output := aStream
]

{ #category : 'measuring' }
AntlrSpeedReport >> timeOf: aBlock [
	"Answer the milliseconds."

	Smalltalk garbageCollect.
	^ aBlock timeToRun asMilliSeconds
]

{ #category : 'measuring' }
AntlrSpeedReport >> usedMemory [
	"Answer the bytes that objects take, without the free space."

	3 timesRepeat: [ Smalltalk garbageCollect ].
	^ (Smalltalk vm parameterAt: 1) - (Smalltalk vm parameterAt: 54)
]
