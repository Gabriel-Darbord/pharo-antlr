Class {
	#name : 'AntlrGrammarLoaderTest',
	#superclass : 'AntlrTestCase',
	#category : 'ANTLR-Tests-Grammar',
	#package : 'ANTLR-Tests',
	#tag : 'Grammar'
}

{ #category : 'tests' }
AntlrGrammarLoaderTest >> testCommandWithUppercaseLetter [
	"The ANTLR tool also takes these."

	| lexer |
	lexer := self compile: 'lexer grammar L;
A : [a] -> Skip ;'.
	self assertEmpty: loader log problems.
	self assert: lexer network lexerActions first typeCode equals: AntlrLexerSkipAction new typeCode
]

{ #category : 'tests' }
AntlrGrammarLoaderTest >> testImport [
	"The rules of the main grammar replace those that it imports."

	| parser |
	loader library at: 'Base' put: 'grammar Base;
tokens { EXTRA }
a : A ;
b : A A ;
A : [a] ;
SPACE : [ ] -> skip ;'.
	parser := self compile: 'grammar Main;
import Base;
a : b ;'.
	self assert: (parser rules collect: [ :each | each name ] as: Array) equals: #( 'a' 'b' ).
	self assert: (parser lexer rules collect: [ :each | each name ] as: Array) equals: #( 'A' 'SPACE' ).
	self assert: (parser vocabulary typeNamed: 'EXTRA') isNotNil
]

{ #category : 'tests' }
AntlrGrammarLoaderTest >> testImportMissing [

	self
		should: [
				self compile: 'grammar Main;
import Base;
a : A ;' ]
		raise: AntlrGrammarError
]

{ #category : 'tests' }
AntlrGrammarLoaderTest >> testLiteralsBecomeTokens [

	| parser |
	parser := self compile: 'grammar G;
s : ''if'' ID | ''+'' ;
ID : [a-z]+ ;
PLUS : ''+'' ;'.
	self assert: ((1 to: 3) collect: [ :each | parser vocabulary displayNameAt: each ] as: Array) equals: #( '''if''' 'ID' '''+''' ).
	self assert: (parser vocabulary symbolicNameAt: 3) equals: 'PLUS'
]

{ #category : 'tests' }
AntlrGrammarLoaderTest >> testLoadNamed [

	loader library at: 'L' put: 'lexer grammar L;
A : ''a'' ;'.
	self assert: (loader loadNamed: 'L') name equals: 'L'
]

{ #category : 'tests' }
AntlrGrammarLoaderTest >> testNoSource [

	self should: [ loader loadNamed: 'Absent' ] raise: AntlrGrammarError
]

{ #category : 'tests' }
AntlrGrammarLoaderTest >> testVocabularyOfATokensFile [
	"The ANTLR tool writes such a file for each grammar."

	| folder parser |
	folder := FileSystem memory root.
	folder / 'L.tokens' writeStreamDo: [ :stream |
			stream << 'A=4
B=9
''b''=9
' ].
	loader library addFolder: folder.
	parser := self compile: 'parser grammar P;
options { tokenVocab = L; }
s : ''b'' A ;'.
	self assertEmpty: loader log problems.
	self assert: (parser vocabulary typeNamed: 'B') equals: 9.
	self assert: (parser vocabulary typeNamed: 'A') equals: 4
]

{ #category : 'tests' }
AntlrGrammarLoaderTest >> testVocabularyOfAnotherGrammar [

	| parser |
	loader library at: 'L' put: 'lexer grammar L;
A : ''a'' ;
B : ''b'' ;'.
	parser := self compile: 'parser grammar P;
options { tokenVocab = L; }
s : ''b'' A ;'.
	self assertEmpty: loader log problems.
	self assert: (parser vocabulary typeNamed: 'B') equals: 2
]
