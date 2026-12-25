"
I am a command of a lexer rule, such as skip or pushMode(NAME).

Internal representation
	name: the name of the command
	argument: the token between the parentheses, or nil
"
Class {
	#name : 'AntlrCommandNode',
	#superclass : 'AntlrNode',
	#instVars : [
		'name',
		'argument'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrCommandNode >> acceptVisitor: aVisitor [

	^ aVisitor visitCommand: self
]

{ #category : 'accessing' }
AntlrCommandNode >> argument [

	^ argument
]

{ #category : 'accessing' }
AntlrCommandNode >> argument: anObject [

	argument := anObject
]

{ #category : 'testing' }
AntlrCommandNode >> changesType [

	^ (name = 'type' and: [ argument isNotNil ]) or: [ name = 'more' and: [ argument isNil ] ]
]

{ #category : 'accessing' }
AntlrCommandNode >> name [

	^ name
]

{ #category : 'accessing' }
AntlrCommandNode >> name: anObject [

	name := anObject
]
