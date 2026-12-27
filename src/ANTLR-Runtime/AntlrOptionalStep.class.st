"
I run one of my alternatives, or none.
"
Class {
	#name : 'AntlrOptionalStep',
	#superclass : 'AntlrChoiceStep',
	#instVars : [
		'isGreedy'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrOptionalStep >> isGreedy [

	^ isGreedy
]

{ #category : 'accessing' }
AntlrOptionalStep >> isGreedy: anObject [

	isGreedy := anObject
]

{ #category : 'running' }
AntlrOptionalStep >> runOn: aParser [
	"The way around me is the last alternative, or the first one when I am not greedy."

	| choice |
	aParser state: state.
	aParser synchronize.
	choice := aParser predict: decision.
	isGreedy ifFalse: [ choice := choice - 1 ].
	(choice between: 1 and: steps size) ifTrue: [ (steps at: choice) runOn: aParser ]
]
