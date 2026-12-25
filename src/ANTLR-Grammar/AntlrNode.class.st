"
I am a node of the tree of a grammar file.

Internal representation
	token: the token that shows my place in the file
"
Class {
	#name : 'AntlrNode',
	#superclass : 'Object',
	#instVars : [
		'token'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
AntlrNode >> column [

	^ token column
]

{ #category : 'accessing' }
AntlrNode >> line [

	^ token line
]

{ #category : 'accessing' }
AntlrNode >> token [

	^ token
]

{ #category : 'accessing' }
AntlrNode >> token: anObject [

	token := anObject
]
