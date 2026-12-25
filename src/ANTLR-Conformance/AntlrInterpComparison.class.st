"
I compare the networks and the problems of many grammars with those of the ANTLR tool.

	AntlrInterpComparison new
		grammarFolder: 'grammars-v4' asFileReference;
		interpFolder: 'interp' asFileReference;
		runOn: aStream

scripts/WriteNetworks.java makes the second folder with the official tool: it has the .interp file of each grammar, and a .problems file with a line for each error and warning.
"
Class {
	#name : 'AntlrInterpComparison',
	#superclass : 'Object',
	#instVars : [
		'grammarFolder',
		'interpFolder',
		'output',
		'counts'
	],
	#category : 'ANTLR-Conformance-Networks',
	#package : 'ANTLR-Conformance',
	#tag : 'Networks'
}

{ #category : 'running' }
AntlrInterpComparison >> compare: aGrammarFile [

	| loader folder compiled |
	loader := AntlrGrammarLoader new.
	loader library addFolder: aGrammarFile parent.
	folder := interpFolder resolve: (aGrammarFile parent relativeTo: grammarFolder).
	compiled := [ self load: aGrammarFile with: loader ]
		            on: Error
		            do: [ :error |
				            ^ self report: #crash for: aGrammarFile details: (String streamContents: [ :stream |
						               stream << error class name << ' ' << error messageText asString << ' ' << error signalerContext printString ]) ].
	compiled do: [ :each | self compare: each with: folder / (each name , '.interp') of: aGrammarFile ].
	self compareProblems: loader log with: folder / (aGrammarFile basenameWithoutExtension , '.problems') of: aGrammarFile
]

{ #category : 'comparing' }
AntlrInterpComparison >> compare: aCompiledGrammar with: anInterpFile of: aGrammarFile [

	| mine theirs index |
	anInterpFile exists ifFalse: [ ^ self report: #missing for: aGrammarFile details: aCompiledGrammar name ].
	mine := AntlrInterpWriter new textOf: aCompiledGrammar.
	theirs := AntlrTextFile contentsOf: anInterpFile.
	mine = theirs ifTrue: [ ^ counts add: #same ].
	index := (1 to: (mine size min: theirs size)) detect: [ :each | (mine at: each) ~= (theirs at: each) ] ifNone: [ 1 ].
	self report: #different for: aGrammarFile details: (String streamContents: [ :stream |
			 stream << aCompiledGrammar name << ' mine ' << (self part: mine at: index) << ' theirs ' << (self part: theirs at: index) ])
]

{ #category : 'comparing' }
AntlrInterpComparison >> compareProblems: aLog with: aFile of: aGrammarFile [
	"Compare the kinds and the lines. The tool can report the same twice, and I report the problems of other grammars too."

	| mine theirs |
	mine := aLog problems
		        select: [ :each | each sourceName isNil or: [ each sourceName = aGrammarFile basename ] ]
		        thenCollect: [ :each |
				        String streamContents: [ :stream |
						        stream << (each isWarning
							         ifTrue: [ 'warning ' ]
							         ifFalse: [ 'error ' ]) << each code printString << ' ' << (each line ifNil: [ -1 ]) printString ] ].
	theirs := aFile contents lines collect: [ :each | ' ' join: (each substrings first: 3) ].
	mine asSet = theirs asSet ifTrue: [ ^ counts add: #sameProblems ].
	self report: #problems for: aGrammarFile details: (String streamContents: [ :stream |
			 stream << 'mine ' << mine asSet asArray sort printString << ' theirs ' << theirs asSet asArray sort printString ])
]

{ #category : 'running' }
AntlrInterpComparison >> grammarFiles [

	^ (grammarFolder allChildrenMatching: '*.g4') sorted: [ :each | each pathString ] ascending
]

{ #category : 'accessing' }
AntlrInterpComparison >> grammarFolder: aFolder [

	grammarFolder := aFolder asFileReference
]

{ #category : 'initialization' }
AntlrInterpComparison >> initialize [

	super initialize.
	counts := Bag new
]

{ #category : 'accessing' }
AntlrInterpComparison >> interpFolder: aFolder [

	interpFolder := aFolder asFileReference
]

{ #category : 'running' }
AntlrInterpComparison >> load: aGrammarFile with: aLoader [
	"Answer the compiled grammar, and its lexer when it is a combined one."

	| compiled |
	compiled := [ aLoader load: (aLoader library sourceOf: aGrammarFile) ]
		            on: AntlrGrammarError
		            do: [ :error | ^ #(  ) ].
	(compiled lexer isNil or: [ compiled lexer sourceName ~= compiled sourceName ]) ifTrue: [ ^ { compiled } ].
	^ {
		  compiled.
		  compiled lexer }
]

{ #category : 'comparing' }
AntlrInterpComparison >> part: aString at: anIndex [

	^ (aString copyFrom: (anIndex - 40 max: 1) to: (anIndex + 40 min: aString size)) printString
]

{ #category : 'comparing' }
AntlrInterpComparison >> report: aSymbol for: aFile details: aString [

	counts add: aSymbol.
	(output << aSymbol << ' ' << (aFile relativeTo: grammarFolder) pathString << ' ')
		<< aString;
		lf
]

{ #category : 'running' }
AntlrInterpComparison >> runOn: aStream [
	"Write a line for each difference. Answer how many files were the same and how many were not."

	output := aStream.
	self grammarFiles do: [ :each | self compare: each ].
	^ counts
]
