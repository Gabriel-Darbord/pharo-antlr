"
I load grammars written in the tests.
"
Class {
	#name : 'AntlrTestCase',
	#superclass : 'TestCase',
	#instVars : [
		'loader'
	],
	#category : 'ANTLR-Tests-Grammar',
	#package : 'ANTLR-Tests',
	#tag : 'Grammar'
}

{ #category : 'testing' }
AntlrTestCase class >> isAbstract [

	^ self == AntlrTestCase
]

{ #category : 'helpers' }
AntlrTestCase >> compile: aString [
	"The name of the file is that of the grammar."

	| words |
	words := aString substrings: ' ;' , String lf.
	^ loader load: (AntlrGrammarSource new
			   name: (words at: (words indexOf: 'grammar') + 1) , '.g4';
			   text: aString;
			   yourself)
]

{ #category : 'helpers' }
AntlrTestCase >> problemsOf: aString [

	[ self compile: aString ]
		on: AntlrGrammarError
		do: [ :error | ^ self textOf: error problems ].
	^ self textOf: loader log problems
]

{ #category : 'running' }
AntlrTestCase >> setUp [

	super setUp.
	loader := AntlrGrammarLoader new
]

{ #category : 'helpers' }
AntlrTestCase >> textOf: problems [
	"Answer a line for each problem. They end like the lines of a literal in the code of a test."

	^ String cr join: (problems collect: [ :each | each printString ])
]
