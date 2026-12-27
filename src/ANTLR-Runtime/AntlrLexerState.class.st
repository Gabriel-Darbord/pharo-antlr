"
I am all the places a lexer can be in after some characters. I remember for each class of characters which state comes next.

Internal representation
	configurations: an Array of AntlrLexerConfiguration. Those of an earlier rule come first.
	targets: the next state by class of characters: nil when it is not computed
	tokenType: the token that ends here, or nil
	actions: what to run for this token, or nil
"
Class {
	#name : 'AntlrLexerState',
	#superclass : 'Object',
	#instVars : [
		'configurations',
		'targets',
		'tokenType',
		'actions'
	],
	#category : 'ANTLR-Runtime-Lexing',
	#package : 'ANTLR-Runtime',
	#tag : 'Lexing'
}

{ #category : 'accessing' }
AntlrLexerState >> actions [

	^ actions
]

{ #category : 'accessing' }
AntlrLexerState >> actions: anObject [

	actions := anObject
]

{ #category : 'accessing' }
AntlrLexerState >> configurations [

	^ configurations
]

{ #category : 'accessing' }
AntlrLexerState >> configurations: anObject [

	configurations := anObject
]

{ #category : 'accessing' }
AntlrLexerState >> targets [

	^ targets
]

{ #category : 'accessing' }
AntlrLexerState >> targets: anObject [

	targets := anObject
]

{ #category : 'accessing' }
AntlrLexerState >> tokenType [

	^ tokenType
]

{ #category : 'accessing' }
AntlrLexerState >> tokenType: anObject [

	tokenType := anObject
]
