"
I compile the tree of a grammar into a network with its names. My subclasses do it for a lexer and for a parser.

I go through the checks and the passes of the ANTLR tool in the same order. I stop after a pass that found an error, because the next one relies on what the last one has checked.

	AntlrParserCompiler new
		log: aProblemLog;
		loader: aGrammarLoader;
		compile: aGrammarNode
"
Class {
	#name : 'AntlrGrammarCompiler',
	#superclass : 'Object',
	#instVars : [
		'grammar',
		'log',
		'loader',
		'tokenTable',
		'symbols',
		'network'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'analyzing' }
AntlrGrammarCompiler >> analyze [

	| analyzer |
	analyzer := AntlrLookAnalyzer new
		            network: network;
		            yourself.
	grammar rules do: [ :each | analyzer firstOf: each index ].
	analyzer cycles ifNotEmpty: [ :cycles | self reportCycles: cycles ]
]

{ #category : 'compiling' }
AntlrGrammarCompiler >> buildNetwork [

	^ self newBuilder
		  grammar: grammar;
		  log: log;
		  tokenTable: tokenTable;
		  build
]

{ #category : 'compiling' }
AntlrGrammarCompiler >> checkGrammar [

	AntlrGrammarChecker new
		log: log;
		visit: grammar.
	log signalErrors
]

{ #category : 'compiling' }
AntlrGrammarCompiler >> checkNames [
	"Only a lexer has names that can conflict."

	
]

{ #category : 'compiling' }
AntlrGrammarCompiler >> checkReferences [

	AntlrReferenceChecker new
		log: log;
		visit: grammar.
	log signalErrors
]

{ #category : 'compiling' }
AntlrGrammarCompiler >> collectSymbols [

	symbols := AntlrSymbolCollector new.
	symbols visit: grammar
]

{ #category : 'compiling' }
AntlrGrammarCompiler >> compile: aGrammar [

	grammar := aGrammar.
	self
		checkReferences;
		checkGrammar;
		prepareRules;
		collectSymbols;
		importTokens;
		defineTokens;
		checkNames.
	log signalErrors.
	network := self buildNetwork.
	log signalErrors.
	self analyze.
	log signalErrors.
	AntlrReturnLinker new link: network.
	^ self newCompiledGrammar
]

{ #category : 'compiling' }
AntlrGrammarCompiler >> compiledClass [

	^ self subclassResponsibility
]

{ #category : 'compiling' }
AntlrGrammarCompiler >> defineTokens [

	self subclassResponsibility
]

{ #category : 'compiling' }
AntlrGrammarCompiler >> importTokens [

	grammar options at: 'tokenVocab' ifPresent: [ :token |
		(loader tokenTableNamed: (grammar optionNamed: 'tokenVocab') for: token) ifNotNil: [ :table | tokenTable import: table ] ]
]

{ #category : 'initialization' }
AntlrGrammarCompiler >> initialize [

	super initialize.
	tokenTable := AntlrTokenTable new
]

{ #category : 'accessing' }
AntlrGrammarCompiler >> loader: aLoader [
	"I ask aLoader for the tokens of the grammar that the option tokenVocab names."

	loader := aLoader
]

{ #category : 'accessing' }
AntlrGrammarCompiler >> log: aLog [

	log := aLog
]

{ #category : 'compiling' }
AntlrGrammarCompiler >> newBuilder [

	^ self subclassResponsibility
]

{ #category : 'compiling' }
AntlrGrammarCompiler >> newCompiledGrammar [

	^ self compiledClass new
		  name: grammar name;
		  sourceName: grammar sourceName;
		  rules: grammar rules asArray;
		  options: grammar options;
		  namedActions: grammar namedActions;
		  network: network;
		  tokenTable: tokenTable;
		  vocabulary: tokenTable asVocabulary;
		  yourself
]

{ #category : 'compiling' }
AntlrGrammarCompiler >> prepareRules [

	grammar rules doWithIndex: [ :each :index | each index: index - 1 ]
]

{ #category : 'analyzing' }
AntlrGrammarCompiler >> reportCycles: aCollection [

	aCollection do: [ :cycle |
			| rules |
			rules := cycle collect: [ :each | grammar rules at: each + 1 ].
			log
				error: 119
				at: rules first token
				message: ('the rule {1} can begin by calling itself through others, which no parser can follow: {2}' format: {
							 rules first name.
							 (' > ' join: (rules , { rules first } collect: [ :each | each name ])) }) ]
]
