"
I am the state where a rule begins.

Internal representation
	stopState: the state where the same rule ends
	isLeftRecursive: true when the rule called itself on its left before it was rewritten as a loop
"
Class {
	#name : 'AntlrRuleStartState',
	#superclass : 'AntlrState',
	#instVars : [
		'stopState',
		'isLeftRecursive'
	],
	#category : 'ANTLR-Network-States',
	#package : 'ANTLR-Network',
	#tag : 'States'
}

{ #category : 'initialization' }
AntlrRuleStartState >> initialize [

	super initialize.
	isLeftRecursive := false
]

{ #category : 'accessing' }
AntlrRuleStartState >> isLeftRecursive [

	^ isLeftRecursive
]

{ #category : 'accessing' }
AntlrRuleStartState >> isLeftRecursive: anObject [

	isLeftRecursive := anObject
]

{ #category : 'testing' }
AntlrRuleStartState >> isRuleStart [

	^ true
]

{ #category : 'accessing' }
AntlrRuleStartState >> stopState [

	^ stopState
]

{ #category : 'accessing' }
AntlrRuleStartState >> stopState: anObject [

	stopState := anObject
]

{ #category : 'accessing' }
AntlrRuleStartState >> typeCode [

	^ 2
]
