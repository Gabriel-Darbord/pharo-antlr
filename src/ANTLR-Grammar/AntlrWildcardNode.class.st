"
I am the dot: any token in a parser rule, any character in a lexer rule.
"
Class {
	#name : 'AntlrWildcardNode',
	#superclass : 'AntlrElementNode',
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrWildcardNode >> acceptVisitor: aVisitor [

	^ aVisitor visitWildcard: self
]

{ #category : 'testing' }
AntlrWildcardNode >> isWildcard [

	^ true
]
