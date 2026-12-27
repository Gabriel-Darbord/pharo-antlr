"
I am a state where the parser or the lexer must choose one of several transitions.

Internal representation
	decision: the number of my decision in the network, from 0, or -1 when there is only one way
	isNonGreedy: true when my block or my loop prefers to end as soon as it can
"
Class {
	#name : 'AntlrDecisionState',
	#superclass : 'AntlrState',
	#instVars : [
		'decision',
		'isNonGreedy'
	],
	#category : 'ANTLR-Network-States',
	#package : 'ANTLR-Network',
	#tag : 'States'
}

{ #category : 'accessing' }
AntlrDecisionState >> decision [

	^ decision
]

{ #category : 'accessing' }
AntlrDecisionState >> decision: anObject [

	decision := anObject
]

{ #category : 'initialization' }
AntlrDecisionState >> initialize [

	super initialize.
	decision := -1.
	isNonGreedy := false
]

{ #category : 'testing' }
AntlrDecisionState >> isDecision [

	^ true
]

{ #category : 'accessing' }
AntlrDecisionState >> isNonGreedy [

	^ isNonGreedy
]

{ #category : 'accessing' }
AntlrDecisionState >> isNonGreedy: anObject [

	isNonGreedy := anObject
]
