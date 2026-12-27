"
I am a reference to a token by its name.

Internal representation
	name: the name of the token
"
Class {
	#name : 'AntlrTokenNode',
	#superclass : 'AntlrElementNode',
	#instVars : [
		'name'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrTokenNode >> acceptVisitor: aVisitor [

	^ aVisitor visitToken: self
]

{ #category : 'testing' }
AntlrTokenNode >> isSetElementInLexer: aBoolean [

	^ aBoolean not
]

{ #category : 'accessing' }
AntlrTokenNode >> name [

	^ name
]

{ #category : 'accessing' }
AntlrTokenNode >> name: anObject [

	name := anObject
]
