Extension { #name : 'AntlrLexerAutomaton' }

{ #category : '*ANTLR-Conformance' }
AntlrLexerAutomaton >> keepsStartOf: aMode [
	"Answer whether the first state of the mode is known. When it depends on a predicate, it is computed for each token."

	^ (starts at: aMode + 1) isNotNil
]
