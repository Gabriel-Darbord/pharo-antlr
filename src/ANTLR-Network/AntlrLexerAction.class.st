"
I am what a lexer does when it has matched a rule: skip the token, change its type or its channel, change the mode, or run code. My instances have no state of a run, so a network shares them.
"
Class {
	#name : 'AntlrLexerAction',
	#superclass : 'Object',
	#category : 'ANTLR-Network-Lexer Actions',
	#package : 'ANTLR-Network',
	#tag : 'Lexer Actions'
}

{ #category : 'testing' }
AntlrLexerAction class >> isAbstract [

	^ self == AntlrLexerAction
]

{ #category : 'comparing' }
AntlrLexerAction >> = anObject [

	^ self class = anObject class and: [ self values = anObject values ]
]

{ #category : 'testing' }
AntlrLexerAction >> dependsOnPosition [

	^ false
]

{ #category : 'comparing' }
AntlrLexerAction >> hash [

	^ self class hash bitXor: self values hash
]

{ #category : 'running' }
AntlrLexerAction >> runOn: aLexer [

	self subclassResponsibility
]

{ #category : 'serializing' }
AntlrLexerAction >> typeCode [
	"Answer the number of my kind in the serialized form of a network."

	^ self subclassResponsibility
]

{ #category : 'serializing' }
AntlrLexerAction >> values [
	"Answer the two numbers that the serialized form of a network keeps of me."

	^ #( 0 0 )
]
