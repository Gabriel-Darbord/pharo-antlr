"
I am the state after a loop.

Internal representation
	loopBackState: the state that goes back to the start of the loop
"
Class {
	#name : 'AntlrLoopEndState',
	#superclass : 'AntlrState',
	#instVars : [
		'loopBackState'
	],
	#category : 'ANTLR-Network-States',
	#package : 'ANTLR-Network',
	#tag : 'States'
}

{ #category : 'testing' }
AntlrLoopEndState >> isLoopEnd [

	^ true
]

{ #category : 'accessing' }
AntlrLoopEndState >> loopBackState [

	^ loopBackState
]

{ #category : 'accessing' }
AntlrLoopEndState >> loopBackState: anObject [

	loopBackState := anObject
]

{ #category : 'accessing' }
AntlrLoopEndState >> typeCode [

	^ 12
]
