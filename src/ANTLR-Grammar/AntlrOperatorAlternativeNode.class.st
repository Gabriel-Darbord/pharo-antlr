"
I am an alternative of a left-recursive rule without the call that began it. My first element is the predicate of my precedence.
"
Class {
	#name : 'AntlrOperatorAlternativeNode',
	#superclass : 'AntlrAlternativeNode',
	#instVars : [
		'leftOperand'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
AntlrOperatorAlternativeNode >> leftOperand [
	"Answer the call that began the alternative, with its label if it had one."

	^ leftOperand
]

{ #category : 'accessing' }
AntlrOperatorAlternativeNode >> leftOperand: anElement [

	leftOperand := anElement
]
