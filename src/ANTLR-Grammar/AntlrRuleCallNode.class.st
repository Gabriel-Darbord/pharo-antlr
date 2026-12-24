"
I am a call to a rule.

Internal representation
	name: the name of the rule
	arguments: the text between the brackets, or nil
	precedence: the precedence a left recursive rule is called with, or nil
"
Class {
	#name : 'AntlrRuleCallNode',
	#superclass : 'AntlrElementNode',
	#instVars : [
		'name',
		'arguments',
		'precedence'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrRuleCallNode >> acceptVisitor: aVisitor [

	^ aVisitor visitRuleCall: self
]

{ #category : 'accessing' }
AntlrRuleCallNode >> arguments [

	^ arguments
]

{ #category : 'accessing' }
AntlrRuleCallNode >> arguments: anObject [

	arguments := anObject
]

{ #category : 'testing' }
AntlrRuleCallNode >> isCallByNameTo: aString [

	^ name = aString
]

{ #category : 'testing' }
AntlrRuleCallNode >> isCallTo: aString [

	^ arguments isNil and: [ name = aString ]
]

{ #category : 'accessing' }
AntlrRuleCallNode >> name [

	^ name
]

{ #category : 'accessing' }
AntlrRuleCallNode >> name: anObject [

	name := anObject
]

{ #category : 'accessing' }
AntlrRuleCallNode >> precedence [

	^ precedence
]

{ #category : 'accessing' }
AntlrRuleCallNode >> precedence: anObject [

	precedence := anObject
]

{ #category : 'accessing' }
AntlrRuleCallNode >> ruleName [

	^ name
]
