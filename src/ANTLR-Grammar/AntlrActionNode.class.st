"
I am a piece of code between braces.

Internal representation
	text: the code, without its braces
	index: my number among the actions of the grammar
	sourceIndex: my number among the actions of my rule as written, from 0
"
Class {
	#name : 'AntlrActionNode',
	#superclass : 'AntlrElementNode',
	#instVars : [
		'text',
		'index',
		'sourceIndex'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrActionNode >> acceptVisitor: aVisitor [

	^ aVisitor visitAction: self
]

{ #category : 'accessing' }
AntlrActionNode >> index [

	^ index
]

{ #category : 'accessing' }
AntlrActionNode >> index: anObject [

	index := anObject
]

{ #category : 'testing' }
AntlrActionNode >> isEmptyMatch [

	^ true
]

{ #category : 'accessing' }
AntlrActionNode >> sourceIndex [

	^ sourceIndex
]

{ #category : 'accessing' }
AntlrActionNode >> sourceIndex: anObject [

	sourceIndex := anObject
]

{ #category : 'accessing' }
AntlrActionNode >> text [

	^ text
]

{ #category : 'accessing' }
AntlrActionNode >> text: anObject [

	text := anObject
]
