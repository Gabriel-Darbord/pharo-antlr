"
I match my block once or not at all: ( a | b )?
"
Class {
	#name : 'AntlrOptionalNode',
	#superclass : 'AntlrRepeatNode',
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrOptionalNode >> acceptVisitor: aVisitor [

	^ aVisitor visitOptional: self
]
