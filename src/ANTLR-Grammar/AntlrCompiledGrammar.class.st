"
I am a grammar that is ready to run: its rules, its network and its token types.
"
Class {
	#name : 'AntlrCompiledGrammar',
	#superclass : 'Object',
	#instVars : [
		'name',
		'sourceName',
		'rules',
		'network',
		'tokenTable',
		'vocabulary',
		'namedActions',
		'options'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'accessing' }
AntlrCompiledGrammar >> lexer [
	"Answer the lexer of a combined grammar, or nil."

	^ nil
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> name [

	^ name
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> name: anObject [

	name := anObject
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> namedActions [

	^ namedActions
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> namedActions: anObject [

	namedActions := anObject
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> network [

	^ network
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> network: anObject [

	network := anObject
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> options [

	^ options
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> options: anObject [

	options := anObject
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> rules [

	^ rules
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> rules: anObject [

	rules := anObject
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> sourceName [

	^ sourceName
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> sourceName: anObject [

	sourceName := anObject
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> tokenTable [

	^ tokenTable
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> tokenTable: anObject [

	tokenTable := anObject
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> vocabulary [

	^ vocabulary
]

{ #category : 'accessing' }
AntlrCompiledGrammar >> vocabulary: anObject [

	vocabulary := anObject
]
