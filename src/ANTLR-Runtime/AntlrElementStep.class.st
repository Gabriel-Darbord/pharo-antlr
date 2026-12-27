"
I am an element of an alternative.

Internal representation
	state: the number of the network state in front of the element
"
Class {
	#name : 'AntlrElementStep',
	#superclass : 'AntlrStep',
	#instVars : [
		'state'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrElementStep >> state [

	^ state
]

{ #category : 'accessing' }
AntlrElementStep >> state: anObject [

	state := anObject
]
