"
I choose one of several alternatives by a prediction.

Internal representation
	state: the number of the network state that decides
	decision: the number of the decision
	steps: the alternatives
"
Class {
	#name : 'AntlrChoiceStep',
	#superclass : 'AntlrStep',
	#instVars : [
		'state',
		'decision',
		'steps'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrChoiceStep >> decision [

	^ decision
]

{ #category : 'accessing' }
AntlrChoiceStep >> decision: anObject [

	decision := anObject
]

{ #category : 'running' }
AntlrChoiceStep >> runOn: aParser [

	aParser state: state.
	aParser synchronize.
	(steps at: (aParser predict: decision)) runOn: aParser
]

{ #category : 'accessing' }
AntlrChoiceStep >> state [

	^ state
]

{ #category : 'accessing' }
AntlrChoiceStep >> state: anObject [

	state := anObject
]

{ #category : 'accessing' }
AntlrChoiceStep >> steps [

	^ steps
]

{ #category : 'accessing' }
AntlrChoiceStep >> steps: anObject [

	steps := anObject
]
