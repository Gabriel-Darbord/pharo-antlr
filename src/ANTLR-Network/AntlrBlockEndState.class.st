"
I am the state where the alternatives of a block meet again.

Internal representation
	startState: the state where the block begins
"
Class {
	#name : 'AntlrBlockEndState',
	#superclass : 'AntlrState',
	#instVars : [
		'startState'
	],
	#category : 'ANTLR-Network-States',
	#package : 'ANTLR-Network',
	#tag : 'States'
}

{ #category : 'testing' }
AntlrBlockEndState >> isBlockEnd [

	^ true
]

{ #category : 'accessing' }
AntlrBlockEndState >> startState [

	^ startState
]

{ #category : 'accessing' }
AntlrBlockEndState >> startState: anObject [

	startState := anObject
]

{ #category : 'accessing' }
AntlrBlockEndState >> typeCode [

	^ 8
]
