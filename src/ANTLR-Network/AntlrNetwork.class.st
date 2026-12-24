"
I am the network of states and transitions that recognizes a grammar. ANTLR calls it an ATN, an augmented transition network.

Each rule has a start state and a stop state. A decision is a state from which more than one way leads on. The start state of a rule can be reached from many places, so a parser keeps the states to come back to.
"
Class {
	#name : 'AntlrNetwork',
	#superclass : 'Object',
	#instVars : [
		'states',
		'decisions',
		'ruleStarts',
		'ruleStops',
		'modeStarts',
		'ruleTokenTypes',
		'lexerActions',
		'maxTokenType',
		'isLexer'
	],
	#category : 'ANTLR-Network-Network',
	#package : 'ANTLR-Network',
	#tag : 'Network'
}

{ #category : 'building' }
AntlrNetwork >> addDecision: aState [
	"The decisions are numbered from 0."

	aState decision: decisions size.
	^ decisions add: aState
]

{ #category : 'building' }
AntlrNetwork >> addState: aState [
	"The states are numbered from 0."

	aState number: states size.
	^ states add: aState
]

{ #category : 'accessing' }
AntlrNetwork >> decisions [

	^ decisions
]

{ #category : 'accessing' }
AntlrNetwork >> decisions: anObject [

	decisions := anObject
]

{ #category : 'initialization' }
AntlrNetwork >> initialize [

	super initialize.
	states := OrderedCollection new.
	decisions := OrderedCollection new.
	modeStarts := OrderedCollection new.
	lexerActions := OrderedCollection new.
	ruleTokenTypes := #(  ).
	isLexer := false
]

{ #category : 'accessing' }
AntlrNetwork >> isLexer [

	^ isLexer
]

{ #category : 'accessing' }
AntlrNetwork >> isLexer: anObject [

	isLexer := anObject
]

{ #category : 'accessing' }
AntlrNetwork >> lexerActions [

	^ lexerActions
]

{ #category : 'accessing' }
AntlrNetwork >> lexerActions: anObject [

	lexerActions := anObject
]

{ #category : 'accessing' }
AntlrNetwork >> maxTokenType [

	^ maxTokenType
]

{ #category : 'accessing' }
AntlrNetwork >> maxTokenType: anObject [

	maxTokenType := anObject
]

{ #category : 'accessing' }
AntlrNetwork >> modeStarts [

	^ modeStarts
]

{ #category : 'accessing' }
AntlrNetwork >> modeStarts: anObject [

	modeStarts := anObject
]

{ #category : 'printing' }
AntlrNetwork >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << states size asString << ' states, ' << decisions size asString << ' decisions)'
]

{ #category : 'building' }
AntlrNetwork >> removeState: aState [
	"Leave a hole, so that the other states keep their numbers."

	states at: aState number + 1 put: nil
]

{ #category : 'building' }
AntlrNetwork >> renumberStates [
	"Close the holes that the removed states left."

	states := states select: [ :each | each isNotNil ].
	states doWithIndex: [ :each :index | each number: index - 1 ]
]

{ #category : 'accessing' }
AntlrNetwork >> ruleCount [

	^ ruleStarts size
]

{ #category : 'accessing' }
AntlrNetwork >> ruleStarts [

	^ ruleStarts
]

{ #category : 'accessing' }
AntlrNetwork >> ruleStarts: anObject [

	ruleStarts := anObject
]

{ #category : 'accessing' }
AntlrNetwork >> ruleStops [

	^ ruleStops
]

{ #category : 'accessing' }
AntlrNetwork >> ruleStops: anObject [

	ruleStops := anObject
]

{ #category : 'accessing' }
AntlrNetwork >> ruleTokenTypes [

	^ ruleTokenTypes
]

{ #category : 'accessing' }
AntlrNetwork >> ruleTokenTypes: anObject [

	ruleTokenTypes := anObject
]

{ #category : 'accessing' }
AntlrNetwork >> stateAt: aNumber [

	^ states at: aNumber + 1
]

{ #category : 'accessing' }
AntlrNetwork >> states [

	^ states
]

{ #category : 'accessing' }
AntlrNetwork >> states: anObject [

	states := anObject
]
