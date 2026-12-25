"
I am a lexer action with a number for argument.

Internal representation
	value: the number of a mode, a token type or a channel
"
Class {
	#name : 'AntlrLexerValueAction',
	#superclass : 'AntlrLexerAction',
	#instVars : [
		'value'
	],
	#category : 'ANTLR-Network-Lexer Actions',
	#package : 'ANTLR-Network',
	#tag : 'Lexer Actions'
}

{ #category : 'testing' }
AntlrLexerValueAction class >> isAbstract [

	^ self == AntlrLexerValueAction
]

{ #category : 'instance creation' }
AntlrLexerValueAction class >> value: anInteger [

	^ self new
		  value: anInteger;
		  yourself
]

{ #category : 'evaluating' }
AntlrLexerValueAction >> value [

	^ value
]

{ #category : 'accessing' }
AntlrLexerValueAction >> value: anObject [

	value := anObject
]

{ #category : 'serializing' }
AntlrLexerValueAction >> values [

	^ {
		  value.
		  0 }
]
