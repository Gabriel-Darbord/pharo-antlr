"
I run the block that was given for an action of the grammar.

Internal representation
	ruleIndex: the index of the rule that holds the action
	actionIndex: the index of the action, counted in the whole lexer
"
Class {
	#name : 'AntlrLexerCustomAction',
	#superclass : 'AntlrLexerAction',
	#instVars : [
		'ruleIndex',
		'actionIndex'
	],
	#category : 'ANTLR-Network-Lexer Actions',
	#package : 'ANTLR-Network',
	#tag : 'Lexer Actions'
}

{ #category : 'accessing' }
AntlrLexerCustomAction >> actionIndex [

	^ actionIndex
]

{ #category : 'accessing' }
AntlrLexerCustomAction >> actionIndex: anObject [

	actionIndex := anObject
]

{ #category : 'testing' }
AntlrLexerCustomAction >> dependsOnPosition [

	^ true
]

{ #category : 'accessing' }
AntlrLexerCustomAction >> ruleIndex [

	^ ruleIndex
]

{ #category : 'accessing' }
AntlrLexerCustomAction >> ruleIndex: anObject [

	ruleIndex := anObject
]

{ #category : 'running' }
AntlrLexerCustomAction >> runOn: aLexer [

	aLexer runAction: actionIndex
]

{ #category : 'serializing' }
AntlrLexerCustomAction >> typeCode [

	^ 1
]

{ #category : 'serializing' }
AntlrLexerCustomAction >> values [

	^ {
		  ruleIndex.
		  actionIndex }
]
