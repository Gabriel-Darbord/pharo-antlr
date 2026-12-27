"
I give the token another type: -> type(NAME)
"
Class {
	#name : 'AntlrLexerTypeAction',
	#superclass : 'AntlrLexerValueAction',
	#category : 'ANTLR-Network-Lexer Actions',
	#package : 'ANTLR-Network',
	#tag : 'Lexer Actions'
}

{ #category : 'running' }
AntlrLexerTypeAction >> runOn: aLexer [

	aLexer type: value
]

{ #category : 'serializing' }
AntlrLexerTypeAction >> typeCode [

	^ 7
]
