"
I am a condition between braces followed by a question mark. The option fail gives the message to report when I answer false.
"
Class {
	#name : 'AntlrPredicateNode',
	#superclass : 'AntlrActionNode',
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrPredicateNode >> acceptVisitor: aVisitor [

	^ aVisitor visitPredicate: self
]

{ #category : 'testing' }
AntlrPredicateNode >> isContextDependent [
	"Answer whether the code refers to an attribute such as $x, so that it needs the context of its rule."

	^ (1 to: text size - 1) anySatisfy: [ :each | (text at: each) = $$ and: [ (text at: each + 1) isLetter or: [ (text at: each + 1) = $_ ] ] ]
]
