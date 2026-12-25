"
I change the current mode: -> mode(NAME)
"
Class {
	#name : 'AntlrLexerModeAction',
	#superclass : 'AntlrLexerValueAction',
	#category : 'ANTLR-Network-Lexer Actions',
	#package : 'ANTLR-Network',
	#tag : 'Lexer Actions'
}

{ #category : 'running' }
AntlrLexerModeAction >> runOn: aLexer [

	aLexer mode: value
]

{ #category : 'serializing' }
AntlrLexerModeAction >> typeCode [

	^ 2
]
