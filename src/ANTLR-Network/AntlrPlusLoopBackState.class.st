"
I am the state after one iteration of a plus loop. I decide whether the loop goes on.
"
Class {
	#name : 'AntlrPlusLoopBackState',
	#superclass : 'AntlrDecisionState',
	#category : 'ANTLR-Network-States',
	#package : 'ANTLR-Network',
	#tag : 'States'
}

{ #category : 'testing' }
AntlrPlusLoopBackState >> isLoopBack [

	^ true
]

{ #category : 'accessing' }
AntlrPlusLoopBackState >> typeCode [

	^ 11
]
