"
I am a lexer grammar that is ready to run.
"
Class {
	#name : 'AntlrCompiledLexer',
	#superclass : 'AntlrCompiledGrammar',
	#instVars : [
		'modeNames',
		'channelNames'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'accessing' }
AntlrCompiledLexer >> channelNames [

	^ channelNames
]

{ #category : 'accessing' }
AntlrCompiledLexer >> channelNames: anObject [

	channelNames := anObject
]

{ #category : 'accessing' }
AntlrCompiledLexer >> modeNames [

	^ modeNames
]

{ #category : 'accessing' }
AntlrCompiledLexer >> modeNames: anObject [

	modeNames := anObject
]
