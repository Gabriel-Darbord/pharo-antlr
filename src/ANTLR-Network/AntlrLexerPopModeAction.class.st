"
I go back to the mode that was left by the last pushMode: -> popMode
"
Class {
	#name : 'AntlrLexerPopModeAction',
	#superclass : 'AntlrLexerAction',
	#category : 'ANTLR-Network-Lexer Actions',
	#package : 'ANTLR-Network',
	#tag : 'Lexer Actions'
}

{ #category : 'running' }
AntlrLexerPopModeAction >> runOn: aLexer [

	aLexer popMode
]

{ #category : 'serializing' }
AntlrLexerPopModeAction >> typeCode [

	^ 4
]
