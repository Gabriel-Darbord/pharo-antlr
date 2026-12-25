"
I compile a parser grammar, or what remains of a combined grammar without its lexer rules.
"
Class {
	#name : 'AntlrParserCompiler',
	#superclass : 'AntlrGrammarCompiler',
	#instVars : [
		'lexer',
		'decisionLooks'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'analyzing' }
AntlrParserCompiler >> analyze [

	| analyzer |
	super analyze.
	log signalErrors.
	analyzer := AntlrLookAnalyzer new
		            network: network;
		            stopAtPredicates;
		            yourself.
	decisionLooks := network decisions collect: [ :each | self looksOf: each with: analyzer ] as: Array
]

{ #category : 'compiling' }
AntlrParserCompiler >> compiledClass [

	^ AntlrCompiledParser
]

{ #category : 'compiling' }
AntlrParserCompiler >> defineTokens [

	grammar tokenNames do: [ :each |
			(tokenTable typeOf: each text) ifNotNil: [
				log warning: 108 at: each message: ('the token {1} is already defined' format: { each text }) ].
			tokenTable defineName: each text ].
	symbols tokens select: [ :each | (tokenTable typeOf: each name) isNil ] thenDo: [ :each |
			log warning: 125 at: each token message: ('no lexer rule makes the token {1}' format: { each name }).
			tokenTable defineName: each name ].
	symbols literals
		select: [ :each | (tokenTable typeOf: each text) isNil ]
		thenDo: [ :each |
		log error: 126 at: each token message: ('no lexer rule makes a token for the literal {1}' format: { each text }) ]
]

{ #category : 'compiling' }
AntlrParserCompiler >> importTokens [

	lexer ifNotNil: [ tokenTable import: lexer tokenTable ].
	super importTokens
]

{ #category : 'accessing' }
AntlrParserCompiler >> lexer: aCompiledLexer [
	"The lexer of a combined grammar, or nil."

	lexer := aCompiledLexer
]

{ #category : 'analyzing' }
AntlrParserCompiler >> looksOf: aDecision with: anAnalyzer [
	"Answer the tokens that each alternative can begin with, or nil when one token is not enough to decide."

	| looks |
	aDecision isNonGreedy ifTrue: [ ^ nil ].
	looks := aDecision transitions collect: [ :each |
			         | look |
			         look := anAnalyzer lookBeyondRuleFrom: each target.
			         look isDecisive ifFalse: [ ^ nil ].
			         look tokens ].
	looks doWithIndex: [ :each :index | (looks first: index - 1) do: [ :other | (each intersects: other) ifTrue: [ ^ nil ] ] ].
	^ looks
]

{ #category : 'compiling' }
AntlrParserCompiler >> newBuilder [

	^ AntlrNetworkBuilder new
]

{ #category : 'compiling' }
AntlrParserCompiler >> newCompiledGrammar [

	^ super newCompiledGrammar
		  lexer: (lexer ifNil: [ loader lexerNamed: (grammar optionNamed: 'tokenVocab') ]);
		  decisionLooks: decisionLooks;
		  yourself
]

{ #category : 'compiling' }
AntlrParserCompiler >> prepareRules [

	AntlrLeftRecursionRewriter new
		log: log;
		rewriteAll: grammar rules.
	log signalErrors.
	super prepareRules
]
