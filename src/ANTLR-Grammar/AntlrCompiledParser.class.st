"
I am a parser grammar that is ready to run.
"
Class {
	#name : 'AntlrCompiledParser',
	#superclass : 'AntlrCompiledGrammar',
	#instVars : [
		'lexer',
		'decisionLooks'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'accessing' }
AntlrCompiledParser >> decisionLooks [

	^ decisionLooks
]

{ #category : 'accessing' }
AntlrCompiledParser >> decisionLooks: anObject [

	decisionLooks := anObject
]

{ #category : 'accessing' }
AntlrCompiledParser >> lexer [

	^ lexer
]

{ #category : 'accessing' }
AntlrCompiledParser >> lexer: anObject [

	lexer := anObject
]
