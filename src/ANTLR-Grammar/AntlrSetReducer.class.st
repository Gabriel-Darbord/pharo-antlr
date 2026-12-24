"
I replace a block whose alternatives each match one symbol by one set. ANTLR does the same, and the shape of its network and of its decisions depends on it.
"
Class {
	#name : 'AntlrSetReducer',
	#superclass : 'AntlrNodeVisitor',
	#instVars : [
		'inLexer'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'reducing' }
AntlrSetReducer >> reduce: anElement [

	self visit: anElement.
	^ anElement asSetInLexer: inLexer
]

{ #category : 'visiting' }
AntlrSetReducer >> visitAlternative: anAlternative [

	anAlternative elements: (anAlternative elements collect: [ :each | self reduce: each ])
]

{ #category : 'visiting' }
AntlrSetReducer >> visitLabel: aLabel [

	aLabel element: (self reduce: aLabel element)
]

{ #category : 'visiting' }
AntlrSetReducer >> visitRepeat: aRepeat [

	aRepeat block: ((self reduce: aRepeat block) asBlockFrom: aRepeat block token)
]

{ #category : 'visiting' }
AntlrSetReducer >> visitRule: aRule [
	"A block with a set stays the block of the rule, so that a rule always has one."

	| block |
	inLexer := aRule isLexerRule.
	block := aRule block.
	(block alternatives first label isNil and: [ block isSetInLexer: inLexer ])
		ifTrue: [ aRule block: (block asSet asBlockFrom: block token) ]
		ifFalse: [ self visit: block ]
]
