"
I take the lexer rules out of a combined grammar and answer the lexer grammar made of them. Each literal of the parser rules that no lexer rule stands for gets a rule T__0, T__1 and so on, before the others.
"
Class {
	#name : 'AntlrRuleMover',
	#superclass : 'AntlrNodeVisitor',
	#instVars : [
		'grammar',
		'literals'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'moving' }
AntlrRuleMover >> copyOptionsTo: aLexer [

	grammar options keysAndValuesDo: [ :name :value |
		(#( 'superClass' 'TokenLabelType' 'tokenVocab' ) includes: name) ifFalse: [ aLexer options at: name put: value ] ].
	grammar namedActions keysAndValuesDo: [ :name :action |
		(name beginsWith: 'lexer::') ifTrue: [ aLexer namedActions at: (name allButFirst: 7) put: action ] ]
]

{ #category : 'initialization' }
AntlrRuleMover >> initialize [

	super initialize.
	literals := OrderedCollection new
]

{ #category : 'moving' }
AntlrRuleMover >> lexerFrom: aCombinedGrammar [
	"Answer the lexer grammar, or nil when there is nothing to put into it."

	grammar := aCombinedGrammar.
	self visit: (self newParserPart: aCombinedGrammar).
	^ self newLexer
]

{ #category : 'moving' }
AntlrRuleMover >> newLexer [

	| lexer aliases |
	lexer := AntlrGrammarNode new.
	lexer
		kind: #lexer;
		name: grammar name , 'Lexer';
		sourceName: grammar sourceName;
		token: grammar token;
		rules: (grammar rules select: [ :each | each isLexerRule ]).
	self copyOptionsTo: lexer.
	aliases := lexer rules collect: [ :each | each literalAlias ] as: Set.
	(literals reject: [ :each | aliases includes: each ]) doWithIndex: [ :each :index |
		lexer rules add: (self newRuleFor: each number: index - 1) beforeIndex: index ].
	^ lexer rules isEmpty ifFalse: [ lexer ]
]

{ #category : 'moving' }
AntlrRuleMover >> newParserPart: aCombinedGrammar [
	"Leave the parser rules in the grammar, and answer it."

	^ aCombinedGrammar copy
		  rules: (aCombinedGrammar rules reject: [ :each | each isLexerRule ]);
		  yourself
]

{ #category : 'moving' }
AntlrRuleMover >> newRuleFor: aLiteral number: anInteger [

	| literal rule |
	literal := AntlrLiteralNode new.
	literal
		token: grammar token;
		text: aLiteral.
	rule := AntlrRuleNode new.
	rule
		token: grammar token;
		name: 'T__' , anInteger printString;
		sourceName: grammar sourceName;
		sourceText: ('{1}: {2};' format: {
						 rule name.
						 aLiteral });
		isImplicit: true;
		block: (literal asBlockFrom: grammar token).
	^ rule
]

{ #category : 'visiting' }
AntlrRuleMover >> visitLiteral: aLiteral [

	(literals includes: aLiteral text) ifFalse: [ literals add: aLiteral text ]
]
