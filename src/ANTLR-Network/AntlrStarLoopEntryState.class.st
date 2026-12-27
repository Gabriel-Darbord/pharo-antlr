"
I decide whether a star loop runs once more or ends.

Internal representation
	loopBackState: the state after one iteration of the loop
	isPrecedenceDecision: true when my loop is the one a left recursive rule was rewritten to
"
Class {
	#name : 'AntlrStarLoopEntryState',
	#superclass : 'AntlrDecisionState',
	#instVars : [
		'loopBackState',
		'isPrecedenceDecision'
	],
	#category : 'ANTLR-Network-States',
	#package : 'ANTLR-Network',
	#tag : 'States'
}

{ #category : 'initialization' }
AntlrStarLoopEntryState >> initialize [

	super initialize.
	isPrecedenceDecision := false
]

{ #category : 'accessing' }
AntlrStarLoopEntryState >> isPrecedenceDecision [

	^ isPrecedenceDecision
]

{ #category : 'accessing' }
AntlrStarLoopEntryState >> isPrecedenceDecision: anObject [

	isPrecedenceDecision := anObject
]

{ #category : 'testing' }
AntlrStarLoopEntryState >> isStarLoopEntry [

	^ true
]

{ #category : 'accessing' }
AntlrStarLoopEntryState >> loopBackState [

	^ loopBackState
]

{ #category : 'accessing' }
AntlrStarLoopEntryState >> loopBackState: anObject [

	loopBackState := anObject
]

{ #category : 'accessing' }
AntlrStarLoopEntryState >> typeCode [

	^ 10
]
