"
I follow each path alone and to its end before I take the next one, as ANTLR does. So I find the configurations in the order of ANTLR. This is slower than to join the paths, so a predictor uses me only where the order matters, before the first token of a decision.

The order matters in two cases:

- ANTLR goes on from a place outside the rule of the decision only for the first path that comes there. An action on this path stops the predicates behind it, but the same place without the action asks them.
- The precedence filter compares the ways out of a loop with the last stack that it saw for each state.

Internal representation
	finished: the places that I followed to the end, with their stacks. There is nothing new behind them
	outside: the places where I went on outside the rule of the decision, with their stacks
"
Class {
	#name : 'AntlrOrderedSimulation',
	#superclass : 'AntlrSimulation',
	#instVars : [
		'finished',
		'outside'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'computing' }
AntlrOrderedSimulation >> begin [

	super begin.
	finished := Set new.
	outside := Set new
]

{ #category : 'closing' }
AntlrOrderedSimulation >> close: aConfiguration depth: anInteger [
	"Go on from here at once. A place where I still am is not finished, and I must go through it again, because the order depends on it."

	| place |
	place := self placeOf: aConfiguration depth: anInteger.
	(finished includes: place) ifTrue: [ ^ self ].
	(automaton closureAt: aConfiguration state) do: [ :each | each follow: aConfiguration in: self depth: anInteger ].
	finished add: place
]

{ #category : 'closing' }
AntlrOrderedSimulation >> closeOutside: aConfiguration depth: anInteger [
	"Only the first path goes on, even when it does not ask the predicates and this one does."

	| place |
	place := self placeOf: aConfiguration depth: 0.
	(outside includes: place) ifTrue: [ ^ self ].
	outside add: place.
	self close: aConfiguration depth: anInteger
]

{ #category : 'private' }
AntlrOrderedSimulation >> placeOf: aConfiguration depth: anInteger [
	"Answer a number that stands for a configuration and a depth."

	^ ((aConfiguration keyAt: anInteger) bitShift: 30) + (stacks numberOf: aConfiguration stack)
]
