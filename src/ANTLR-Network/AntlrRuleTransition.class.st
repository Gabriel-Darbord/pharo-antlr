"
I call a rule. My target is the state where that rule begins.

Internal representation
	ruleIndex: the index of the rule I call
	precedence: the precedence I call the rule with, 0 for a rule that is not left recursive
	followState: the state to go on with after the rule
"
Class {
	#name : 'AntlrRuleTransition',
	#superclass : 'AntlrTransition',
	#instVars : [
		'ruleIndex',
		'precedence',
		'followState'
	],
	#category : 'ANTLR-Network-Transitions',
	#package : 'ANTLR-Network',
	#tag : 'Transitions'
}

{ #category : 'accessing' }
AntlrRuleTransition >> followState [

	^ followState
]

{ #category : 'accessing' }
AntlrRuleTransition >> followState: anObject [

	followState := anObject
]

{ #category : 'testing' }
AntlrRuleTransition >> isRule [

	^ true
]

{ #category : 'accessing' }
AntlrRuleTransition >> nextState [

	^ followState
]

{ #category : 'accessing' }
AntlrRuleTransition >> nextState: aState [

	followState := aState
]

{ #category : 'accessing' }
AntlrRuleTransition >> precedence [

	^ precedence
]

{ #category : 'accessing' }
AntlrRuleTransition >> precedence: anObject [

	precedence := anObject
]

{ #category : 'accessing' }
AntlrRuleTransition >> ruleIndex [

	^ ruleIndex
]

{ #category : 'accessing' }
AntlrRuleTransition >> ruleIndex: anObject [

	ruleIndex := anObject
]

{ #category : 'accessing' }
AntlrRuleTransition >> typeCode [

	^ 3
]

{ #category : 'accessing' }
AntlrRuleTransition >> values [

	^ { target number. ruleIndex. precedence }
]
