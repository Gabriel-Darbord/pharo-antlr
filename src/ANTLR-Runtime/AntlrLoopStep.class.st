"
I run a step again and again. A prediction tells when to stop.

Internal representation
	state: the number of the state before the first iteration
	loopBackState: the number of the state after an iteration
	decision: the number of the decision
	step: what I repeat
	isGreedy: whether to go on when both are possible
"
Class {
	#name : 'AntlrLoopStep',
	#superclass : 'AntlrStep',
	#instVars : [
		'state',
		'loopBackState',
		'decision',
		'step',
		'isGreedy'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrLoopStep >> decision [

	^ decision
]

{ #category : 'accessing' }
AntlrLoopStep >> decision: anObject [

	decision := anObject
]

{ #category : 'accessing' }
AntlrLoopStep >> isGreedy [

	^ isGreedy
]

{ #category : 'accessing' }
AntlrLoopStep >> isGreedy: anObject [

	isGreedy := anObject
]

{ #category : 'running' }
AntlrLoopStep >> iterateOn: aParser [
	"Run my step once, and make sure that the parser can go on after it."

	step runOn: aParser.
	aParser state: loopBackState.
	aParser synchronize
]

{ #category : 'accessing' }
AntlrLoopStep >> loopBackState [

	^ loopBackState
]

{ #category : 'accessing' }
AntlrLoopStep >> loopBackState: anObject [

	loopBackState := anObject
]

{ #category : 'accessing' }
AntlrLoopStep >> state [

	^ state
]

{ #category : 'accessing' }
AntlrLoopStep >> state: anObject [

	state := anObject
]

{ #category : 'accessing' }
AntlrLoopStep >> step [

	^ step
]

{ #category : 'accessing' }
AntlrLoopStep >> step: anObject [

	step := anObject
]

{ #category : 'running' }
AntlrLoopStep >> wantsMoreOf: aParser [
	"The way out is the second alternative of the decision, or the first one when I am not greedy."

	^ (aParser predict: decision) = (isGreedy
			   ifTrue: [ 1 ]
			   ifFalse: [ 2 ])
]
