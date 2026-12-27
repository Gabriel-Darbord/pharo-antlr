"
I am a range of characters: 'a'..'z'.

Internal representation
	from: the first character, an AntlrLiteralNode
	to: the last character, an AntlrLiteralNode
"
Class {
	#name : 'AntlrCharacterRangeNode',
	#superclass : 'AntlrElementNode',
	#instVars : [
		'from',
		'to'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrCharacterRangeNode >> acceptVisitor: aVisitor [

	^ aVisitor visitCharacterRange: self
]

{ #category : 'accessing' }
AntlrCharacterRangeNode >> from [

	^ from
]

{ #category : 'accessing' }
AntlrCharacterRangeNode >> from: anObject [

	from := anObject
]

{ #category : 'testing' }
AntlrCharacterRangeNode >> isSetElementInLexer: aBoolean [

	^ aBoolean and: [ from codePoint isNotNil and: [ to codePoint isNotNil ] ]
]

{ #category : 'accessing' }
AntlrCharacterRangeNode >> to [

	^ to
]

{ #category : 'accessing' }
AntlrCharacterRangeNode >> to: anObject [

	to := anObject
]
