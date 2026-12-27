"
I match my block any number of times: ( a | b )*
"
Class {
	#name : 'AntlrStarNode',
	#superclass : 'AntlrRepeatNode',
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrStarNode >> acceptVisitor: aVisitor [

	^ aVisitor visitStar: self
]
