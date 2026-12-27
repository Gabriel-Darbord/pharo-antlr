"
I consume nothing.

Internal representation
	outermostPrecedenceReturn: when I go back from a left recursive rule that was called with the lowest precedence, the index of that rule; else -1
"
Class {
	#name : 'AntlrEpsilonTransition',
	#superclass : 'AntlrTransition',
	#instVars : [
		'outermostPrecedenceReturn'
	],
	#category : 'ANTLR-Network-Transitions',
	#package : 'ANTLR-Network',
	#tag : 'Transitions'
}

{ #category : 'initialization' }
AntlrEpsilonTransition >> initialize [

	super initialize.
	outermostPrecedenceReturn := -1
]

{ #category : 'testing' }
AntlrEpsilonTransition >> isPlainEpsilon [

	^ true
]

{ #category : 'accessing' }
AntlrEpsilonTransition >> outermostPrecedenceReturn [

	^ outermostPrecedenceReturn
]

{ #category : 'accessing' }
AntlrEpsilonTransition >> outermostPrecedenceReturn: anObject [

	outermostPrecedenceReturn := anObject
]

{ #category : 'accessing' }
AntlrEpsilonTransition >> typeCode [

	^ 1
]
