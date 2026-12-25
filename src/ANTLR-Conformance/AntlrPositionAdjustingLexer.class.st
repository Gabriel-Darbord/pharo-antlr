"
I end a token earlier than its rule does. The test PositionAdjustingLexer has such a lexer, where a keyword is a keyword only when something else comes after it.
"
Class {
	#name : 'AntlrPositionAdjustingLexer',
	#superclass : 'AntlrLexer',
	#category : 'ANTLR-Conformance-Descriptors',
	#package : 'ANTLR-Conformance',
	#tag : 'Descriptors'
}

{ #category : 'running' }
AntlrPositionAdjustingLexer >> endTokenAfter: aSize [

	position := tokenStart + aSize
]

{ #category : 'running' }
AntlrPositionAdjustingLexer >> newToken [
	"In this grammar, the type 4 is the keyword tokens, and the type 5 is a label."

	type = 4 ifTrue: [ self endTokenAfter: 'tokens' size ].
	type = 5 ifTrue: [ self endTokenAfter: (self text findFirst: [ :each | (each isAlphaNumeric or: [ each = $_ ]) not ]) - 1 ].
	^ super newToken
]
