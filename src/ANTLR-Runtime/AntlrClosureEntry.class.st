"
I am a state that a simulation has reached without reading a token, with the stacks it was reached with so far.

A rule is often called from many places at once. The simulation puts these calls together in one stack before it goes into the rule, so that it goes there one time only. When another call comes later, I am pending again.

It must find the same as if it followed each stack alone. At the loop of a left-recursive rule, the stack decides where to go on. So I take only the stacks that decide the same, in my rule and in each rule that both return to. AntlrSimulation>>#canJoin:with:in: tells this. A stack that I do not take gets an entry of its own, in the same AntlrClosurePlace.

Internal representation
	configuration: the state with its alternative, condition and stack
	depth: the number of rules that were called since the rule of the decision. It only counts for predicates
	isPending: true when my stack has grown since the simulation went on from me
"
Class {
	#name : 'AntlrClosureEntry',
	#superclass : 'Object',
	#instVars : [
		'configuration',
		'depth',
		'isPending'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'accessing' }
AntlrClosureEntry >> configuration [

	^ configuration
]

{ #category : 'initialization' }
AntlrClosureEntry >> configuration: aConfiguration depth: anInteger [

	configuration := aConfiguration.
	depth := anInteger.
	isPending := true
]

{ #category : 'accessing' }
AntlrClosureEntry >> depth [

	^ depth
]

{ #category : 'accessing' }
AntlrClosureEntry >> isPending [

	^ isPending
]

{ #category : 'accessing' }
AntlrClosureEntry >> isPending: anObject [

	isPending := anObject
]
