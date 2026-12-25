"
I am a block followed by ?, * or +.

Internal representation
	block: what I repeat, an AntlrBlockNode
	isGreedy: false when a second ? follows, which asks for the shortest match
"
Class {
	#name : 'AntlrRepeatNode',
	#superclass : 'AntlrElementNode',
	#instVars : [
		'block',
		'isGreedy'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
AntlrRepeatNode >> block [

	^ block
]

{ #category : 'accessing' }
AntlrRepeatNode >> block: anObject [

	block := anObject
]

{ #category : 'initialization' }
AntlrRepeatNode >> initialize [

	super initialize.
	isGreedy := true
]

{ #category : 'accessing' }
AntlrRepeatNode >> isGreedy [

	^ isGreedy
]

{ #category : 'accessing' }
AntlrRepeatNode >> isGreedy: anObject [

	isGreedy := anObject
]
