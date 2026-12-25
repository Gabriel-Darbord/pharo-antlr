"
I am a state of a network: a place in a rule. My transitions say what can follow.

A state has either transitions that consume no input, or one transition that consumes a token or a character.

Internal representation
	number: my place in the network, from 0
	ruleIndex: the index of the rule I belong to, from 0
	transitions: my transitions, in the order of the alternatives they begin
	epsilonOnly: true when none of my transitions consumes input
"
Class {
	#name : 'AntlrState',
	#superclass : 'Object',
	#instVars : [
		'number',
		'ruleIndex',
		'transitions',
		'epsilonOnly'
	],
	#category : 'ANTLR-Network-States',
	#package : 'ANTLR-Network',
	#tag : 'States'
}

{ #category : 'adding' }
AntlrState >> addTransition: aTransition [

	self addTransition: aTransition at: transitions size + 1
]

{ #category : 'adding' }
AntlrState >> addTransition: aTransition at: anIndex [
	"Add a transition unless I have an equal one to the same state."

	epsilonOnly := transitions isEmpty
		               ifTrue: [ aTransition isEpsilon ]
		               ifFalse: [ epsilonOnly and: [ aTransition isEpsilon ] ].
	(transitions anySatisfy: [ :each | each isSameAs: aTransition ]) ifTrue: [ ^ self ].
	transitions := (transitions first: anIndex - 1) , { aTransition } , (transitions allButFirst: anIndex - 1)
]

{ #category : 'accessing' }
AntlrState >> epsilonOnly [

	^ epsilonOnly
]

{ #category : 'accessing' }
AntlrState >> firstTransition [

	^ transitions first
]

{ #category : 'initialization' }
AntlrState >> initialize [

	super initialize.
	number := -1.
	ruleIndex := -1.
	transitions := #(  ).
	epsilonOnly := false
]

{ #category : 'testing' }
AntlrState >> isBasic [

	^ false
]

{ #category : 'testing' }
AntlrState >> isBlockEnd [

	^ false
]

{ #category : 'testing' }
AntlrState >> isBlockStart [

	^ false
]

{ #category : 'testing' }
AntlrState >> isDecision [

	^ false
]

{ #category : 'testing' }
AntlrState >> isLoopBack [
	"Answer whether I come after one iteration of a loop."

	^ false
]

{ #category : 'testing' }
AntlrState >> isLoopEnd [

	^ false
]

{ #category : 'testing' }
AntlrState >> isPrecedenceDecision [

	^ false
]

{ #category : 'testing' }
AntlrState >> isRule [
	"A transition into a rule answers true."

	^ false
]

{ #category : 'testing' }
AntlrState >> isRuleStart [

	^ false
]

{ #category : 'testing' }
AntlrState >> isRuleStop [

	^ false
]

{ #category : 'testing' }
AntlrState >> isStarLoopEntry [

	^ false
]

{ #category : 'accessing' }
AntlrState >> number [

	^ number
]

{ #category : 'accessing' }
AntlrState >> number: anObject [

	number := anObject
]

{ #category : 'printing' }
AntlrState >> printOn: aStream [

	aStream
		<< self class name;
		<< ' ';
		print: number
]

{ #category : 'accessing' }
AntlrState >> ruleIndex [

	^ ruleIndex
]

{ #category : 'accessing' }
AntlrState >> ruleIndex: anObject [

	ruleIndex := anObject
]

{ #category : 'accessing' }
AntlrState >> transitions [

	^ transitions
]

{ #category : 'accessing' }
AntlrState >> transitions: anObject [

	transitions := anObject
]

{ #category : 'accessing' }
AntlrState >> typeCode [
	"Answer the number of my kind in the serialized form of a network."

	^ self subclassResponsibility
]
