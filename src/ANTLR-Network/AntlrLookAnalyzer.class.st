"
I compute the tokens that can come next after a state, without predicting anything.

What a rule can begin with is computed once. I either look past the predicates or stop at them.
"
Class {
	#name : 'AntlrLookAnalyzer',
	#superclass : 'Object',
	#instVars : [
		'network',
		'isBlindToPredicates',
		'firsts',
		'pending',
		'cycles'
	],
	#category : 'ANTLR-Network-Looking',
	#package : 'ANTLR-Network',
	#tag : 'Looking'
}

{ #category : 'accessing' }
AntlrLookAnalyzer >> cycles [
	"Answer the rules that can call themselves before they read a token, as Arrays of rule indexes."

	^ cycles
]

{ #category : 'analyzing' }
AntlrLookAnalyzer >> firstOf: aRuleIndex [
	"Answer what the rule can begin with. Nothing is added for a rule that is being computed."

	| look |
	(firsts at: aRuleIndex + 1) ifNotNil: [ :known | ^ known ].
	(pending includes: aRuleIndex) ifTrue: [
			cycles add: (pending copyFrom: (pending indexOf: aRuleIndex) to: pending size) asArray.
			^ AntlrLook new ].
	pending addLast: aRuleIndex.
	look := self lookFrom: (network ruleStarts at: aRuleIndex + 1) to: nil.
	pending removeLast.
	^ firsts at: aRuleIndex + 1 put: look
]

{ #category : 'private' }
AntlrLookAnalyzer >> followOf: aTransition addingTo: aLook [

	| first |
	first := self firstOf: aTransition ruleIndex.
	aLook addFirst: first.
	^ first reachesEnd ifTrue: [ aTransition followState ]
]

{ #category : 'initialization' }
AntlrLookAnalyzer >> initialize [

	super initialize.
	isBlindToPredicates := true.
	pending := OrderedCollection new.
	cycles := OrderedCollection new
]

{ #category : 'analyzing' }
AntlrLookAnalyzer >> lookBeyondRuleFrom: aState [
	"Answer what can come next. After the end of the rule comes what follows any call to it, which the network must tell by its transitions."

	| look |
	look := AntlrLook new.
	self walkFrom: aState into: look atState: [ :state | true ].
	^ look
]

{ #category : 'analyzing' }
AntlrLookAnalyzer >> lookFrom: aState to: anEndState [
	"Answer what can come next. The end is anEndState, or the end of the rule."

	| look |
	look := AntlrLook new.
	self walkFrom: aState into: look atState: [ :state |
			(state == anEndState or: [ state isRuleStop ])
				ifTrue: [
						look reachesEnd: true.
						false ]
				ifFalse: [ true ] ].
	^ look
]

{ #category : 'accessing' }
AntlrLookAnalyzer >> network: aNetwork [

	network := aNetwork.
	firsts := Array new: aNetwork ruleCount
]

{ #category : 'accessing' }
AntlrLookAnalyzer >> stopAtPredicates [

	isBlindToPredicates := false
]

{ #category : 'private' }
AntlrLookAnalyzer >> targetOf: aTransition addingTo: aLook [
	"Answer the state to go on with, or nil when the transition reads a token."

	aTransition isRule ifTrue: [ ^ self followOf: aTransition addingTo: aLook ].
	aTransition isPredicate ifTrue: [
			isBlindToPredicates ifTrue: [ ^ aTransition target ].
			aLook hitsPredicate: true.
			^ nil ].
	aTransition isEpsilon ifTrue: [ ^ aTransition target ].
	aLook tokens addAll: (aTransition labelSetUpTo: network maxTokenType).
	^ nil
]

{ #category : 'private' }
AntlrLookAnalyzer >> walkFrom: aState into: aLook atState: aBlock [
	"Follow the transitions that read nothing. aBlock answers whether to go on from a state."

	| visited waiting |
	visited := IdentitySet new.
	waiting := OrderedCollection with: aState.
	[ waiting isEmpty ] whileFalse: [
			| state |
			state := waiting removeLast.
			(visited includes: state) ifFalse: [
					visited add: state.
					(aBlock value: state) ifTrue: [
						state transitions do: [ :each | (self targetOf: each addingTo: aLook) ifNotNil: [ :next | waiting addLast: next ] ] ] ] ]
]
