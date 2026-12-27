"
I am a state where a block of alternatives begins.

Internal representation
	endState: the state where the alternatives meet again
"
Class {
	#name : 'AntlrBlockStartState',
	#superclass : 'AntlrDecisionState',
	#instVars : [
		'endState'
	],
	#category : 'ANTLR-Network-States',
	#package : 'ANTLR-Network',
	#tag : 'States'
}

{ #category : 'accessing' }
AntlrBlockStartState >> endState [

	^ endState
]

{ #category : 'accessing' }
AntlrBlockStartState >> endState: anObject [

	endState := anObject
]

{ #category : 'testing' }
AntlrBlockStartState >> isBlockStart [

	^ true
]
