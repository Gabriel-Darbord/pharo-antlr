"
I put the token on a channel: -> channel(NAME)
"
Class {
	#name : 'AntlrLexerChannelAction',
	#superclass : 'AntlrLexerValueAction',
	#category : 'ANTLR-Network-Lexer Actions',
	#package : 'ANTLR-Network',
	#tag : 'Lexer Actions'
}

{ #category : 'running' }
AntlrLexerChannelAction >> runOn: aLexer [

	aLexer channel: value
]

{ #category : 'serializing' }
AntlrLexerChannelAction >> typeCode [

	^ 0
]
