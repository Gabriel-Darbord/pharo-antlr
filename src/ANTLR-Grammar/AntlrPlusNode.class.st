"
I match my block at least once: ( a | b )+
"
Class {
	#name : 'AntlrPlusNode',
	#superclass : 'AntlrRepeatNode',
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrPlusNode >> acceptVisitor: aVisitor [

	^ aVisitor visitPlus: self
]
