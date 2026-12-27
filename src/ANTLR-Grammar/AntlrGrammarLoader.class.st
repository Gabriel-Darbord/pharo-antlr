"
I compile a grammar together with those it needs: the lexer of a combined grammar, and the lexer that the option tokenVocab names.
"
Class {
	#name : 'AntlrGrammarLoader',
	#superclass : 'Object',
	#instVars : [
		'library',
		'log',
		'compiled',
		'pending'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'loading' }
AntlrGrammarLoader >> compileLexer: aGrammar [

	^ AntlrLexerCompiler new
		  log: log;
		  loader: self;
		  compile: aGrammar
]

{ #category : 'loading' }
AntlrGrammarLoader >> compileParser: aGrammar [

	| grammar compiler |
	grammar := aGrammar.
	compiler := AntlrParserCompiler new
		            log: log;
		            loader: self;
		            yourself.
	aGrammar isCombined ifTrue: [
			| mover |
			mover := AntlrRuleMover new.
			(mover lexerFrom: aGrammar) ifNotNil: [ :lexer | compiler lexer: (self compileLexer: lexer) ].
			grammar := mover newParserPart: aGrammar ].
	^ compiler compile: grammar
]

{ #category : 'loading' }
AntlrGrammarLoader >> compiledNamed: aName from: aSource [

	^ compiled at: aName ifAbsentPut: [
			  pending add: aName.
			  [ self load: aSource ] ensure: [ pending removeLast ] ]
]

{ #category : 'initialization' }
AntlrGrammarLoader >> initialize [

	super initialize.
	library := AntlrGrammarLibrary new.
	log := AntlrProblemLog new.
	compiled := Dictionary new.
	pending := OrderedCollection new
]

{ #category : 'compiling' }
AntlrGrammarLoader >> lexerNamed: aName [
	"Answer the lexer that a parser grammar took its tokens from, or nil."

	| grammar |
	grammar := compiled at: aName ifAbsent: [ ^ nil ].
	^ grammar network isLexer ifTrue: [ grammar ]
]

{ #category : 'accessing' }
AntlrGrammarLoader >> library [

	^ library
]

{ #category : 'accessing' }
AntlrGrammarLoader >> library: aLibrary [

	library := aLibrary
]

{ #category : 'loading' }
AntlrGrammarLoader >> load: aSource [
	"Answer the compiled grammar. Signal an AntlrGrammarError when it has an error."

	| grammar |
	grammar := AntlrGrammarReader new
		           library: library log: log;
		           read: aSource.
	log signalErrors.
	AntlrSetReducer new visit: grammar.
	^ grammar isLexer
		  ifTrue: [ self compileLexer: grammar ]
		  ifFalse: [ self compileParser: grammar ]
]

{ #category : 'loading' }
AntlrGrammarLoader >> loadNamed: aName [
	"Answer the compiled grammar of the library that has this name."

	| source |
	source := library sourceNamed: aName.
	source ifNil: [
			log error: 7 at: nil message: ('there is no grammar {1}' format: { aName }).
			log signalErrors ].
	^ self load: source
]

{ #category : 'accessing' }
AntlrGrammarLoader >> log [

	^ log
]

{ #category : 'loading' }
AntlrGrammarLoader >> tokenTableNamed: aName for: aToken [
	"Answer the tokens of another grammar, for the option at aToken. They come from the grammar, or from the file that the ANTLR tool wrote for it."

	| table |
	(pending includes: aName) ifFalse: [
			table := (library sourceNamed: aName)
				         ifNotNil: [ :source | (self compiledNamed: aName from: source) tokenTable ]
				         ifNil: [
				         (library fileNamed: aName , '.tokens') ifNotNil: [ :file |
					         AntlrTokenTable fromTokensFile: (AntlrTextFile contentsOf: file) ] ] ].
	table ifNil: [ log error: 114 at: aToken message: ('no grammar {1} is found to take the tokens from' format: { aName }) ].
	^ table
]
