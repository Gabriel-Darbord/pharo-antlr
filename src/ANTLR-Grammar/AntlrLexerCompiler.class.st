"
I compile a lexer grammar.
"
Class {
	#name : 'AntlrLexerCompiler',
	#superclass : 'AntlrGrammarCompiler',
	#instVars : [
		'modeNames'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'analyzing' }
AntlrLexerCompiler >> analyze [

	| analyzer |
	super analyze.
	log signalErrors.
	analyzer := AntlrLookAnalyzer new
		            network: network;
		            yourself.
	grammar rules select: [ :each | each isFragment not and: [ (analyzer firstOf: each index) reachesEnd ] ] thenDo: [ :each |
			log
				warning: 146
				at: each token
				message: ('the rule {1} can match nothing, and the lexer would then stay where it is' format: { each name }) ]
]

{ #category : 'accessing' }
AntlrLexerCompiler >> channelNames [

	^ (grammar channelNames collect: [ :each | each text ]) removeDuplicates
]

{ #category : 'checking' }
AntlrLexerCompiler >> checkChannel: aToken [

	| name |
	name := aToken text.
	(tokenTable typeOf: name) ifNotNil: [
		log error: 161 at: aToken message: ('the channel {1} has the name of a token' format: { name }) ].
	(self isReserved: name) ifTrue: [
		log error: 172 at: aToken message: ('the name {1} is reserved, and no channel can have it' format: { name }) ].
	(modeNames includes: name) ifTrue: [
		log error: 162 at: aToken message: ('the channel {1} has the name of a mode' format: { name }) ]
]

{ #category : 'checking' }
AntlrLexerCompiler >> checkMode: aName [

	| token |
	token := grammar modeTokens at: aName ifAbsent: [ grammar token ].
	(aName ~= 'DEFAULT_MODE' and: [ self isReserved: aName ]) ifTrue: [
		log error: 173 at: token message: ('the name {1} is reserved, and no mode can have it' format: { aName }) ].
	(tokenTable typeOf: aName) ifNotNil: [
		log error: 170 at: token message: ('the mode {1} has the name of a token' format: { aName }) ]
]

{ #category : 'checking' }
AntlrLexerCompiler >> checkNames [

	modeNames do: [ :each | self checkMode: each ].
	grammar channelNames do: [ :each | self checkChannel: each ].
	AntlrTokenConflictChecker new
		log: log;
		check: grammar rules
]

{ #category : 'compiling' }
AntlrLexerCompiler >> compiledClass [

	^ AntlrCompiledLexer
]

{ #category : 'compiling' }
AntlrLexerCompiler >> defineLiterals [
	"A literal that two rules match says no token."

	| conflicts |
	conflicts := Set new.
	grammar rules do: [ :each |
			each literalAlias ifNotNil: [ :literal |
					(tokenTable includesLiteral: literal)
						ifTrue: [ conflicts add: literal ]
						ifFalse: [ tokenTable defineName: each name literal: literal ] ] ].
	conflicts do: [ :each | tokenTable removeLiteral: each ]
]

{ #category : 'compiling' }
AntlrLexerCompiler >> defineTokens [

	grammar tokenNames do: [ :each | tokenTable defineName: each text ].
	grammar rules
		reject: [ :each | each isFragment or: [ each hasTypeOrMoreCommand ] ]
		thenDo: [ :each | tokenTable defineName: each name ].
	self defineLiterals
]

{ #category : 'testing' }
AntlrLexerCompiler >> isReserved: aName [

	^ AntlrGrammarChecker reservedNames includes: aName
]

{ #category : 'compiling' }
AntlrLexerCompiler >> newBuilder [

	^ AntlrLexerNetworkBuilder new
		  modeNames: modeNames;
		  channelNames: self channelNames;
		  yourself
]

{ #category : 'compiling' }
AntlrLexerCompiler >> newCompiledGrammar [

	^ super newCompiledGrammar
		  modeNames: modeNames asArray;
		  channelNames: self channelNames asArray;
		  yourself
]

{ #category : 'compiling' }
AntlrLexerCompiler >> prepareRules [
	"A mode counts from its first rule. The lexer numbers the modes in this order."

	super prepareRules.
	modeNames := (grammar rules collect: [ :each | each modeName ]) removeDuplicates
]
