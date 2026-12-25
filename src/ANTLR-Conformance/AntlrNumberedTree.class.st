"
I am a node that shows which alternative of its rule was taken.
"
Class {
	#name : 'AntlrNumberedTree',
	#superclass : 'AntlrRuleTree',
	#category : 'ANTLR-Conformance-Descriptors',
	#package : 'ANTLR-Conformance',
	#tag : 'Descriptors'
}

{ #category : 'printing' }
AntlrNumberedTree >> printNameOn: aStream [

	super printNameOn: aStream.
	alternative = 0 ifTrue: [ ^ self ].
	aStream << ':'.
	aStream print: alternative
]
