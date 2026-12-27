"
I am a literal such as 'while'.

Internal representation
	text: the literal as written, with its quotes and its escapes
"
Class {
	#name : 'AntlrLiteralNode',
	#superclass : 'AntlrElementNode',
	#instVars : [
		'text'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrLiteralNode >> acceptVisitor: aVisitor [

	^ aVisitor visitLiteral: self
]

{ #category : 'accessing' }
AntlrLiteralNode >> aliasLiteral [

	^ options isEmpty ifTrue: [ text ]
]

{ #category : 'accessing' }
AntlrLiteralNode >> codePoint [

	^ AntlrEscapes codePointOf: text
]

{ #category : 'accessing' }
AntlrLiteralNode >> codePoints [

	^ AntlrEscapes codePointsOf: text
]

{ #category : 'testing' }
AntlrLiteralNode >> isLiteral [

	^ true
]

{ #category : 'testing' }
AntlrLiteralNode >> isSetElementInLexer: aBoolean [

	^ aBoolean not or: [ self codePoint isNotNil ]
]

{ #category : 'accessing' }
AntlrLiteralNode >> text [

	^ text
]

{ #category : 'accessing' }
AntlrLiteralNode >> text: anObject [

	text := anObject
]
