"
I throw the token away: -> skip
"
Class {
	#name : 'AntlrLexerSkipAction',
	#superclass : 'AntlrLexerAction',
	#category : 'ANTLR-Network-Lexer Actions',
	#package : 'ANTLR-Network',
	#tag : 'Lexer Actions'
}

{ #category : 'running' }
AntlrLexerSkipAction >> runOn: aLexer [

	aLexer skip
]

{ #category : 'serializing' }
AntlrLexerSkipAction >> typeCode [

	^ 6
]
