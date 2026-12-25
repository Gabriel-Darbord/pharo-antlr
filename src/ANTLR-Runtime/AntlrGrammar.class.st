"
I am a grammar that is ready to run. I am made from the text or the file of an ANTLR 4 grammar, and I can be used for any number of texts.

	(AntlrGrammar fromString: 'lexer grammar Words; WORD: [a-z]+; WS: [ \t\r\n]+ -> skip;') tokensOf: 'one two'

I keep what I learnt from one text for the next one, so the first text takes longer than the others.
"
Class {
	#name : 'AntlrGrammar',
	#superclass : 'Object',
	#instVars : [
		'lexer',
		'parser',
		'lexerAutomaton',
		'code',
		'warnings',
		'lexerClass',
		'rules',
		'parserAutomaton',
		'parserClass'
	],
	#category : 'ANTLR-Runtime-Grammars',
	#package : 'ANTLR-Runtime',
	#tag : 'Grammars'
}

{ #category : 'instance creation' }
AntlrGrammar class >> fromFile: aFile [
	"Read a grammar. The grammars that it names, for its tokens or to import them, are in the same folder. So a parser grammar brings its lexer with it."

	^ self fromFile: aFile code: [ :code |  ]
]

{ #category : 'instance creation' }
AntlrGrammar class >> fromFile: aFile code: aBlock [
	"aBlock gives an AntlrEmbeddedCode the blocks that stand for the code in the grammar."

	| file loader |
	file := aFile asFileReference.
	loader := AntlrGrammarLoader new.
	loader library addFolder: file parent.
	^ self load: (loader library sourceOf: file) with: loader code: aBlock
]

{ #category : 'instance creation' }
AntlrGrammar class >> fromString: aString [
	"Read a grammar. Signal an AntlrGrammarError when it has an error."

	^ self fromString: aString code: [ :code |  ]
]

{ #category : 'instance creation' }
AntlrGrammar class >> fromString: aString code: aBlock [
	"aBlock gives an AntlrEmbeddedCode the blocks that stand for the code in the grammar."

	^ self
		  load: (AntlrGrammarSource new
				   text: aString;
				   yourself)
		  with: AntlrGrammarLoader new
		  code: aBlock
]

{ #category : 'instance creation' }
AntlrGrammar class >> load: aSource with: aLoader code: aBlock [
	"aLoader has the library where the other grammars are."

	| compiled code |
	compiled := aLoader load: aSource.
	code := AntlrEmbeddedCode new.
	aBlock cull: code.
	^ self new
		  prepare: compiled code: code log: aLoader log;
		  yourself
]

{ #category : 'accessing' }
AntlrGrammar >> code [

	^ code
]

{ #category : 'accessing' }
AntlrGrammar >> code: anObject [

	code := anObject
]

{ #category : 'accessing' }
AntlrGrammar >> lexer [

	^ lexer
]

{ #category : 'accessing' }
AntlrGrammar >> lexer: anObject [

	lexer := anObject
]

{ #category : 'accessing' }
AntlrGrammar >> lexerAutomaton [

	^ lexerAutomaton
]

{ #category : 'accessing' }
AntlrGrammar >> lexerClass [

	^ lexerClass
]

{ #category : 'accessing' }
AntlrGrammar >> lexerClass: anObject [

	lexerClass := anObject
]

{ #category : 'parsing' }
AntlrGrammar >> lexerOn: aString [
	"Answer a lexer that reads aString."

	^ lexerClass new
		  automaton: lexerAutomaton source: aString;
		  yourself
]

{ #category : 'parsing' }
AntlrGrammar >> parse: aString [
	"Answer the tree of aString for the first rule of the grammar. Signal an AntlrParseError if there are errors."

	^ self parse: aString from: rules first name
]

{ #category : 'parsing' }
AntlrGrammar >> parse: aString from: aRuleName [
	"Answer the tree of aString for the rule. Signal an AntlrParseError if there are errors. Resume it to get the tree anyway."

	| run tree |
	run := self parserOn: aString.
	tree := run parse: aRuleName.
	^ run errors ifEmpty: [ tree ] ifNotEmpty: [ :errors |
			  AntlrParseError new
				  errors: errors;
				  tree: tree;
				  signal ]
]

{ #category : 'accessing' }
AntlrGrammar >> parser [

	^ parser
]

{ #category : 'accessing' }
AntlrGrammar >> parser: anObject [

	parser := anObject
]

{ #category : 'accessing' }
AntlrGrammar >> parserAutomaton [

	^ parserAutomaton
]

{ #category : 'accessing' }
AntlrGrammar >> parserClass [

	^ parserClass
]

{ #category : 'parsing' }
AntlrGrammar >> parserOn: aString [
	"Answer a parser that reads aString. Use it instead of parse: to get the tree of a text with errors, to add listeners, or to change how the parser works."

	parser ifNil: [ AntlrRunError signal: 'a lexer grammar cannot parse' ].
	^ parserClass new
		  automaton: parserAutomaton;
		  rules: rules;
		  vocabulary: parser vocabulary;
		  lexer: (self lexerOn: aString);
		  yourself
]

{ #category : 'initialization' }
AntlrGrammar >> prepare: aCompiledGrammar code: anEmbeddedCode log: aLog [

	code := anEmbeddedCode.
	aCompiledGrammar network isLexer
		ifTrue: [ self prepareLexer: aCompiledGrammar log: aLog ]
		ifFalse: [
				aCompiledGrammar lexer
					ifNil: [
							aLog
								error: nil
								at: nil
								message: ('the parser grammar {1} names no lexer grammar in its option tokenVocab' format: { aCompiledGrammar name }) ]
					ifNotNil: [ :compiled | self prepareLexer: compiled log: aLog ].
				self prepareParser: aCompiledGrammar log: aLog ].
	code unused do: [ :each | aLog error: nil at: nil message: ('there is a block for {1}, which does not exist' format: { each }) ].
	aLog signalErrors.
	warnings := aLog warnings
]

{ #category : 'initialization' }
AntlrGrammar >> prepareLexer: aCompiledLexer log: aLog [

	| binder |
	lexer := aCompiledLexer.
	binder := AntlrCodeBinder new
		          code: code;
		          log: aLog;
		          yourself.
	lexerClass := binder classFor: lexer given: code lexerClass default: AntlrLexer.
	binder bind: lexer.
	lexerAutomaton := AntlrLexerAutomaton new
		                  network: lexer network;
		                  actions: binder actions;
		                  predicates: binder predicates;
		                  yourself
]

{ #category : 'initialization' }
AntlrGrammar >> prepareParser: aCompiledParser log: aLog [

	| binder |
	parser := aCompiledParser.
	binder := AntlrCodeBinder new
		          code: code;
		          log: aLog;
		          yourself.
	parserClass := binder classFor: parser given: code parserClass default: AntlrParser.
	binder bind: parser.
	parserAutomaton := AntlrParserAutomaton new
		                   network: parser network;
		                   predicates: binder predicates;
		                   actions: binder actions;
		                   yourself.
	rules := AntlrStepBuilder new
		         compiled: parser;
		         code: binder;
		         build.
	code nodeClass ifNotNil: [ :class | rules do: [ :each | each nodeClass: class ] ]
]

{ #category : 'printing' }
AntlrGrammar >> printOn: aStream [

	super printOn: aStream.
	(parser ifNil: [ lexer ]) ifNotNil: [ :main | aStream << ' (' << main name << ')' ]
]

{ #category : 'accessing' }
AntlrGrammar >> rules [

	^ rules
]

{ #category : 'accessing' }
AntlrGrammar >> rules: anObject [

	rules := anObject
]

{ #category : 'parsing' }
AntlrGrammar >> tokensOf: aString [
	"Answer all the tokens of aString. The last one stands for its end."

	^ (self lexerOn: aString) tokens
]

{ #category : 'accessing' }
AntlrGrammar >> warnings [
	"Answer what was found in the grammar that is no error, but may be a mistake."

	^ warnings
]
