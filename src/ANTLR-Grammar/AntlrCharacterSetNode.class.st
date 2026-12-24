"
I am a set of characters between brackets, in a lexer rule: [a-zA-Z_]

Internal representation
	text: the set as written, with its brackets
"
Class {
	#name : 'AntlrCharacterSetNode',
	#superclass : 'AntlrElementNode',
	#instVars : [
		'text'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrCharacterSetNode >> acceptVisitor: aVisitor [

	^ aVisitor visitCharacterSet: self
]

{ #category : 'accessing' }
AntlrCharacterSetNode >> text [

	^ text
]

{ #category : 'accessing' }
AntlrCharacterSetNode >> text: anObject [

	text := anObject
]
