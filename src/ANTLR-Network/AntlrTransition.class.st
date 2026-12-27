"
I am an edge between two states of a network. My subclasses say what it takes to go through me: a symbol of the input, a call to another rule, the answer of a predicate, or nothing.

Internal representation
	target: the state I lead to
"
Class {
	#name : 'AntlrTransition',
	#superclass : 'Object',
	#instVars : [
		'target'
	],
	#category : 'ANTLR-Network-Transitions',
	#package : 'ANTLR-Network',
	#tag : 'Transitions'
}

{ #category : 'instance creation' }
AntlrTransition class >> to: aState [

	^ self new
		  target: aState;
		  yourself
]

{ #category : 'instance creation' }
AntlrTransition class >> to: aState matching: anIntervalSet [
	"Answer the simplest transition that matches the set."

	anIntervalSet intervalCount = 1 ifFalse: [ ^ (AntlrSetTransition to: aState) set: anIntervalSet ].
	^ anIntervalSet min = anIntervalSet max
		  ifTrue: [ (AntlrAtomTransition to: aState) label: anIntervalSet min ]
		  ifFalse: [
				  (AntlrRangeTransition to: aState)
					  from: anIntervalSet min;
					  to: anIntervalSet max ]
]

{ #category : 'testing' }
AntlrTransition >> canBeMerged [
	"Answer whether one transition can stand for me and a neighbour of mine, because I match a set of symbols."

	^ false
]

{ #category : 'testing' }
AntlrTransition >> isAction [

	^ false
]

{ #category : 'testing' }
AntlrTransition >> isEpsilon [

	^ true
]

{ #category : 'testing' }
AntlrTransition >> isPlainEpsilon [

	^ false
]

{ #category : 'testing' }
AntlrTransition >> isPredicate [

	^ false
]

{ #category : 'testing' }
AntlrTransition >> isRule [

	^ false
]

{ #category : 'testing' }
AntlrTransition >> isSameAs: aTransition [
	"Answer whether aTransition leads to the same state as I do under the same condition. As in ANTLR, all the transitions that consume nothing count as one condition."

	target == aTransition target ifFalse: [ ^ false ].
	self isEpsilon ifTrue: [ ^ aTransition isEpsilon ].
	^ self labelSet isNotNil and: [ self labelSet = aTransition labelSet ]
]

{ #category : 'testing' }
AntlrTransition >> isSetLabel [

	^ false
]

{ #category : 'accessing' }
AntlrTransition >> labelSet [

	^ nil
]

{ #category : 'matching' }
AntlrTransition >> labelSetUpTo: aMaximum [
	"Answer the symbols I match, when aMaximum is the greatest one."

	^ self labelSet
]

{ #category : 'testing' }
AntlrTransition >> matches: aSymbol upTo: aMaximum [

	^ false
]

{ #category : 'accessing' }
AntlrTransition >> nextState [
	"Answer where to go on after me. For a call to a rule it is the state after the call."

	^ target
]

{ #category : 'accessing' }
AntlrTransition >> nextState: aState [

	target := aState
]

{ #category : 'printing' }
AntlrTransition >> printOn: aStream [

	aStream
		<< self class name;
		<< ' to ';
		print: target number
]

{ #category : 'accessing' }
AntlrTransition >> target [

	^ target
]

{ #category : 'accessing' }
AntlrTransition >> target: anObject [

	target := anObject
]

{ #category : 'accessing' }
AntlrTransition >> values [
	"Answer the three numbers that the serialized form of a network keeps of me."

	^ #( 0 0 0 )
]
