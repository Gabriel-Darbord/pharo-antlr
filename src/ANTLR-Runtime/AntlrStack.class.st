"
I am the rules a prediction has called and not yet left. I say where it goes on after the rule it is in. A lexer has one stack for a configuration. A parser merges the stacks of configurations that are otherwise equal, so I am a graph: I may have several parents, each with its own return state.

	stack := AntlrStack root pushReturnTo: 12.
	stack topReturnState. ""12""

The same return state pushed twice on one stack gives the same object, so stacks are compared by identity.

Internal representation
	parents: the stacks below me, in the order of the return states
	returnStates: the numbers of the states to go on from, in ascending order. The root has the number that emptyReturnState answers.
	children: the stacks pushed on me, by return state
"
Class {
	#name : 'AntlrStack',
	#superclass : 'Object',
	#instVars : [
		'parents',
		'returnStates',
		'children'
	],
	#category : 'ANTLR-Runtime-Lexing',
	#package : 'ANTLR-Runtime',
	#tag : 'Lexing'
}

{ #category : 'instance creation' }
AntlrStack class >> emptyReturnState [

	^ 16r7FFFFFFF
]

{ #category : 'instance creation' }
AntlrStack class >> root [
	"Answer a new empty stack. All the stacks that come from it are compared by identity."

	^ self new
		  parents: #(  );
		  returnStates: { self emptyReturnState };
		  yourself
]

{ #category : 'accessing' }
AntlrStack >> children [

	^ children
]

{ #category : 'accessing' }
AntlrStack >> children: anObject [

	children := anObject
]

{ #category : 'testing' }
AntlrStack >> hasRoot [
	"Answer whether nothing may be left to return to. The root has the greatest number, so it is the last one."

	^ returnStates last = self class emptyReturnState
]

{ #category : 'testing' }
AntlrStack >> isRoot [

	^ parents isEmpty
]

{ #category : 'accessing' }
AntlrStack >> parents [

	^ parents
]

{ #category : 'accessing' }
AntlrStack >> parents: anObject [

	parents := anObject
]

{ #category : 'printing' }
AntlrStack >> printOn: aStream [

	self isRoot ifTrue: [ ^ aStream << '$' ].
	self size = 1 ifTrue: [
			^ aStream
				  print: self topReturnState;
				  space;
				  print: parents first ].
	aStream << '['.
	1 to: self size do: [ :index |
			index > 1 ifTrue: [ aStream << ', ' ].
			(returnStates at: index) = self class emptyReturnState
				ifTrue: [ aStream << '$' ]
				ifFalse: [
						aStream
							print: (returnStates at: index);
							space;
							print: (parents at: index) ] ].
	aStream << ']'
]

{ #category : 'adding' }
AntlrStack >> pushReturnTo: aStateNumber [

	children ifNil: [ children := SmallDictionary new ].
	^ children at: aStateNumber ifAbsentPut: [
			  AntlrStack new
				  parents: { self };
				  returnStates: { aStateNumber };
				  yourself ]
]

{ #category : 'accessing' }
AntlrStack >> returnStates [

	^ returnStates
]

{ #category : 'accessing' }
AntlrStack >> returnStates: anObject [

	returnStates := anObject
]

{ #category : 'accessing' }
AntlrStack >> size [

	^ returnStates size
]

{ #category : 'accessing' }
AntlrStack >> topReturnState [

	^ returnStates first
]
