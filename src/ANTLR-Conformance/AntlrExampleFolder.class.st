"
I am a folder of grammars-v4 with what the script ParseExamples.java wrote for it: the start rule, the grammars and the example files.
"
Class {
	#name : 'AntlrExampleFolder',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'expected',
		'start',
		'grammarFiles',
		'examples',
		'exclusion'
	],
	#category : 'ANTLR-Conformance-Examples',
	#package : 'ANTLR-Conformance',
	#tag : 'Examples'
}

{ #category : 'reading' }
AntlrExampleFolder >> exampleNamed: aPath [
	"Answer the text of an example file. A mark of the byte order stays, as in Java."

	^ AntlrTextFile decode: ((folder resolve: aPath asFileReference path) binaryReadStreamDo: [ :stream | stream upToEnd ])
]

{ #category : 'accessing' }
AntlrExampleFolder >> examples [

	^ examples
]

{ #category : 'accessing' }
AntlrExampleFolder >> examples: anObject [

	examples := anObject
]

{ #category : 'accessing' }
AntlrExampleFolder >> exclusion [

	^ exclusion
]

{ #category : 'accessing' }
AntlrExampleFolder >> exclusion: anObject [

	exclusion := anObject
]

{ #category : 'accessing' }
AntlrExampleFolder >> expected [

	^ expected
]

{ #category : 'accessing' }
AntlrExampleFolder >> expected: anObject [

	expected := anObject
]

{ #category : 'reading' }
AntlrExampleFolder >> expectedFor: aPath [

	^ AntlrExampleResult readFrom: (expected resolve: (aPath , '.txt') asFileReference path)
]

{ #category : 'accessing' }
AntlrExampleFolder >> folder [

	^ folder
]

{ #category : 'accessing' }
AntlrExampleFolder >> folder: anObject [

	folder := anObject
]

{ #category : 'reading' }
AntlrExampleFolder >> folder: aFolder expected: anotherFolder [

	folder := aFolder.
	expected := anotherFolder.
	grammarFiles := OrderedCollection new.
	examples := OrderedCollection new.
	(expected / 'folder.txt') contents linesDo: [ :line | line ifNotEmpty: [ self readLine: line ] ]
]

{ #category : 'accessing' }
AntlrExampleFolder >> grammarFiles [

	^ grammarFiles
]

{ #category : 'accessing' }
AntlrExampleFolder >> grammarFiles: anObject [

	grammarFiles := anObject
]

{ #category : 'reading' }
AntlrExampleFolder >> isLeftOut [

	^ exclusion isNotNil
]

{ #category : 'reading' }
AntlrExampleFolder >> load [
	"Answer the grammar of the folder. The folder gives the lexer first, in case the option tokenVocab does not name it."

	| loader compiled |
	loader := AntlrGrammarLoader new.
	loader library addFolder: folder.
	compiled := grammarFiles collect: [ :each | loader load: (loader library sourceOf: each) ].
	compiled last lexer ifNil: [ compiled last lexer: compiled first ].
	^ AntlrGrammar new
		  prepare: compiled last code: AntlrEmbeddedCode new log: loader log;
		  yourself
]

{ #category : 'reading' }
AntlrExampleFolder >> readLine: aLine [

	| value |
	value := (aLine copyAfter: $:) trimLeft.
	(aLine copyUpTo: $:) caseOf: {
			([ 'left out' ] -> [ exclusion := value ]).
			([ 'start' ] -> [ start := value ]).
			([ 'grammar' ] -> [ grammarFiles add: folder / value ]).
			([ 'example' ] -> [ examples add: value ]) }
]

{ #category : 'accessing' }
AntlrExampleFolder >> start [

	^ start
]

{ #category : 'accessing' }
AntlrExampleFolder >> start: anObject [

	start := anObject
]
