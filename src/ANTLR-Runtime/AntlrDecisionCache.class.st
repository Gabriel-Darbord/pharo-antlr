"
I keep what was learnt for one decision of a grammar. The next predictions, in the same text or in another one, find it here.

Internal representation
	state: the state of the network that decides
	states: the prediction states, each one as its own key
	start: the state before the first token
	startsByPrecedence: the same for the loop of a left-recursive rule, where it depends on the precedence
"
Class {
	#name : 'AntlrDecisionCache',
	#superclass : 'Object',
	#instVars : [
		'state',
		'states',
		'start',
		'startsByPrecedence'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'initialization' }
AntlrDecisionCache >> initialize [

	super initialize.
	states := Dictionary new
]

{ #category : 'testing' }
AntlrDecisionCache >> isPrecedenceDecision [

	^ state isPrecedenceDecision
]

{ #category : 'private' }
AntlrDecisionCache >> keep: aPredictionState number: anInteger [

	aPredictionState configurations freeze.
	aPredictionState number: anInteger
]

{ #category : 'accessing' }
AntlrDecisionCache >> knownStateLike: aPredictionState [
	"Answer the state that has no difference to this one, or keep this one."

	| first |
	first := states at: aPredictionState ifAbsent: [
			         self keep: aPredictionState number: states size.
			         ^ states at: aPredictionState put: aPredictionState ].
	(first variantLike: aPredictionState) ifNotNil: [ :known | ^ known ].
	self keep: aPredictionState number: first number.
	first addVariant: aPredictionState.
	^ aPredictionState
]

{ #category : 'accessing' }
AntlrDecisionCache >> number [
	"Answer the number of the decision in the grammar, from 0."

	^ state decision
]

{ #category : 'printing' }
AntlrDecisionCache >> printStatesOn: aStream names: aVocabulary [
	"Write a line for each token that leads from a state to another one, as ANTLR does."

	(states values sorted: #number ascending) do: [ :each |
			each targetsDo: [ :type :target |
					target number ifNotNil: [
							aStream
								print: each;
								<< '-';
								<< (aVocabulary displayNameAt: type);
								<< '->';
								print: target;
								lf ] ] ]
]

{ #category : 'accessing' }
AntlrDecisionCache >> start [

	^ start
]

{ #category : 'accessing' }
AntlrDecisionCache >> start: anObject [

	start := anObject
]

{ #category : 'accessing' }
AntlrDecisionCache >> startFor: aPrecedence [
	"Answer the state before the first token, or nil when it is not known yet."

	^ startsByPrecedence ifNil: [ start ] ifNotNil: [ startsByPrecedence at: aPrecedence ifAbsent: [ nil ] ]
]

{ #category : 'accessing' }
AntlrDecisionCache >> startFor: aPrecedence put: aPredictionState [

	^ state isPrecedenceDecision
		  ifTrue: [
				  startsByPrecedence ifNil: [ startsByPrecedence := Dictionary new ].
				  startsByPrecedence at: aPrecedence put: aPredictionState ]
		  ifFalse: [ start := aPredictionState ]
]

{ #category : 'accessing' }
AntlrDecisionCache >> startsByPrecedence [

	^ startsByPrecedence
]

{ #category : 'accessing' }
AntlrDecisionCache >> state [

	^ state
]

{ #category : 'accessing' }
AntlrDecisionCache >> state: anObject [

	state := anObject
]

{ #category : 'accessing' }
AntlrDecisionCache >> states [

	^ states
]
