"
I guard an operator of a left recursive rule: the operator may follow only when the precedence of the current call is at most mine. The rewriting of the rule makes me.

Internal representation
	precedence: the precedence of the operator, from 1
"
Class {
	#name : 'AntlrPrecedenceNode',
	#superclass : 'AntlrElementNode',
	#instVars : [
		'precedence'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrPrecedenceNode >> acceptVisitor: aVisitor [

	^ aVisitor visitPrecedence: self
]

{ #category : 'accessing' }
AntlrPrecedenceNode >> precedence [

	^ precedence
]

{ #category : 'accessing' }
AntlrPrecedenceNode >> precedence: anObject [

	precedence := anObject
]
