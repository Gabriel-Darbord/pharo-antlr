"
I am a choice between single tokens or single characters. I am written ~( A | B ), or I replace a block whose alternatives are all single tokens.

Internal representation
	elements: tokens, literals, ranges and sets of characters
	isInverted: true when I match what is not in the set
"
Class {
	#name : 'AntlrSetNode',
	#superclass : 'AntlrElementNode',
	#instVars : [
		'elements',
		'isInverted'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrSetNode >> acceptVisitor: aVisitor [

	^ aVisitor visitSet: self
]

{ #category : 'accessing' }
AntlrSetNode >> elements [

	^ elements
]

{ #category : 'accessing' }
AntlrSetNode >> elements: anObject [

	elements := anObject
]

{ #category : 'initialization' }
AntlrSetNode >> initialize [

	super initialize.
	elements := OrderedCollection new.
	isInverted := false
]

{ #category : 'accessing' }
AntlrSetNode >> isInverted [

	^ isInverted
]

{ #category : 'accessing' }
AntlrSetNode >> isInverted: anObject [

	isInverted := anObject
]
