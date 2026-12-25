"
I mark the place of an action. I consume nothing.

Internal representation
	ruleIndex: the index of the rule that holds the action
	actionIndex: in a lexer, the index of the action in the network; in a parser, -1
"
Class {
	#name : 'AntlrActionTransition',
	#superclass : 'AntlrTransition',
	#instVars : [
		'ruleIndex',
		'actionIndex'
	],
	#category : 'ANTLR-Network-Transitions',
	#package : 'ANTLR-Network',
	#tag : 'Transitions'
}

{ #category : 'accessing' }
AntlrActionTransition >> actionIndex [

	^ actionIndex
]

{ #category : 'accessing' }
AntlrActionTransition >> actionIndex: anObject [

	actionIndex := anObject
]

{ #category : 'testing' }
AntlrActionTransition >> isAction [

	^ true
]

{ #category : 'accessing' }
AntlrActionTransition >> ruleIndex [

	^ ruleIndex
]

{ #category : 'accessing' }
AntlrActionTransition >> ruleIndex: anObject [

	ruleIndex := anObject
]

{ #category : 'accessing' }
AntlrActionTransition >> typeCode [

	^ 6
]

{ #category : 'accessing' }
AntlrActionTransition >> values [

	^ { ruleIndex. actionIndex. 0 }
]
