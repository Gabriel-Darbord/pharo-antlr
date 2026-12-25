"
I print the tokens.
"
Class {
	#name : 'AntlrLeafListener',
	#superclass : 'AntlrDescriptorListener',
	#category : 'ANTLR-Conformance-Descriptors',
	#package : 'ANTLR-Conformance',
	#tag : 'Descriptors'
}

{ #category : 'events' }
AntlrLeafListener >> onToken: aLeaf [

	run writeLine: aLeaf text
]
