"
I have the entries of a simulation that differ only in their stacks.

A new stack joins an entry when the two can be followed together. Usually one or two entries take all the stacks. But in a long chain of operators, no two of the stacks can be joined: there is one for each operator, and to compare all of them with each other takes too long. So only my first entries take other stacks. A later entry keeps the stack that it was made with, and I find it by the number of this stack.

Internal representation
	joined: the first entries, which take other stacks
	others: the later entries, by the numbers of their stacks, or nil when there are none
"
Class {
	#name : 'AntlrClosurePlace',
	#superclass : 'Object',
	#instVars : [
		'joined',
		'others'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'accessing' }
AntlrClosurePlace class >> maxJoined [
	"Answer how many entries take other stacks."

	^ 4
]

{ #category : 'adding' }
AntlrClosurePlace >> add: anEntry in: aSimulation [

	joined size < self class maxJoined ifTrue: [ ^ joined addLast: anEntry ].
	others ifNil: [ others := AntlrNumberMap new ].
	^ others at: (aSimulation stacks numberOf: anEntry configuration stack) put: anEntry
]

{ #category : 'accessing' }
AntlrClosurePlace >> entryFor: aConfiguration in: aSimulation [
	"Answer the entry that takes the stack of aConfiguration, or nil."

	| stack ruleIndex |
	stack := aConfiguration stack.
	ruleIndex := aConfiguration state ruleIndex.
	^ joined
		  detect: [ :each | aSimulation canJoin: each configuration stack with: stack in: ruleIndex ]
		  ifNone: [ others ifNotNil: [ others at: (aSimulation stacks numberOf: stack) ifAbsent: [ nil ] ] ]
]

{ #category : 'initialization' }
AntlrClosurePlace >> initialize [

	super initialize.
	joined := OrderedCollection new: 2
]
