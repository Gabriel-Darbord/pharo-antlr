"
I keep the text that was matched and go on, so that the next rule completes the token: -> more
"
Class {
	#name : 'AntlrLexerMoreAction',
	#superclass : 'AntlrLexerAction',
	#category : 'ANTLR-Network-Lexer Actions',
	#package : 'ANTLR-Network',
	#tag : 'Lexer Actions'
}

{ #category : 'running' }
AntlrLexerMoreAction >> runOn: aLexer [

	aLexer more
]

{ #category : 'serializing' }
AntlrLexerMoreAction >> typeCode [

	^ 3
]
