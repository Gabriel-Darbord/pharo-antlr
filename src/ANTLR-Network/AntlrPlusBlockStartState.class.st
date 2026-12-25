"
I begin the body of a loop that runs at least once: ( a | b )+

Internal representation
	loopBackState: the state that decides whether the loop goes on
"
Class {
	#name : 'AntlrPlusBlockStartState',
	#superclass : 'AntlrBlockStartState',
	#instVars : [
		'loopBackState'
	],
	#category : 'ANTLR-Network-States',
	#package : 'ANTLR-Network',
	#tag : 'States'
}

{ #category : 'accessing' }
AntlrPlusBlockStartState >> loopBackState [

	^ loopBackState
]

{ #category : 'accessing' }
AntlrPlusBlockStartState >> loopBackState: anObject [

	loopBackState := anObject
]

{ #category : 'accessing' }
AntlrPlusBlockStartState >> typeCode [

	^ 4
]
