"
I print the operands of the left-recursive rule e.
"
Class {
	#name : 'AntlrOperatorListener',
	#superclass : 'AntlrDescriptorListener',
	#category : 'ANTLR-Conformance-Descriptors',
	#package : 'ANTLR-Conformance',
	#tag : 'Descriptors'
}

{ #category : 'events' }
AntlrOperatorListener >> exitE: aNode [

	aNode children size = 3 ifFalse: [ ^ run writeLine: (aNode tokenNamed: 'INT') text ].
	run writeLine: ('{1} {2} {1}' format: (aNode rules collect: [ :each | each start text ]))
]
