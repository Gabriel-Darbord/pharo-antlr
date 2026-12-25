"
I am an operator of a left-recursive rule. When I begin, the node that is ready becomes the left operand of a new node.

Internal representation
	leftLabel: the label of the left operand, or nil
	isLeftList: whether this label stands for a list
	startState: the first state of the rule
"
Class {
	#name : 'AntlrOperatorStep',
	#superclass : 'AntlrAlternativeStep',
	#instVars : [
		'leftLabel',
		'isLeftList',
		'startState'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrOperatorStep >> isLeftList [

	^ isLeftList
]

{ #category : 'accessing' }
AntlrOperatorStep >> isLeftList: anObject [

	isLeftList := anObject
]

{ #category : 'accessing' }
AntlrOperatorStep >> leftLabel [

	^ leftLabel
]

{ #category : 'accessing' }
AntlrOperatorStep >> leftLabel: anObject [

	leftLabel := anObject
]

{ #category : 'running' }
AntlrOperatorStep >> runOn: aParser [

	aParser pushOperatorOf: startState leftLabel: leftLabel isList: isLeftList.
	super runOn: aParser
]

{ #category : 'accessing' }
AntlrOperatorStep >> startState [

	^ startState
]

{ #category : 'accessing' }
AntlrOperatorStep >> startState: anObject [

	startState := anObject
]
