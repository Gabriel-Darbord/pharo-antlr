"
I enter a mode and remember the one I leave: -> pushMode(NAME)
"
Class {
	#name : 'AntlrLexerPushModeAction',
	#superclass : 'AntlrLexerValueAction',
	#category : 'ANTLR-Network-Lexer Actions',
	#package : 'ANTLR-Network',
	#tag : 'Lexer Actions'
}

{ #category : 'running' }
AntlrLexerPushModeAction >> runOn: aLexer [

	aLexer pushMode: value
]

{ #category : 'serializing' }
AntlrLexerPushModeAction >> typeCode [

	^ 5
]
