"
I print the tokens of the rule a.
"
Class {
	#name : 'AntlrTokenGetterListener',
	#superclass : 'AntlrDescriptorListener',
	#category : 'ANTLR-Conformance-Descriptors',
	#package : 'ANTLR-Conformance',
	#tag : 'Descriptors'
}

{ #category : 'events' }
AntlrTokenGetterListener >> exitA: aNode [

	| numbers |
	numbers := (aNode tokensNamed: 'INT') collect: [ :each | each text ].
	run writeLine: (numbers size = 2
			 ifTrue: [
					 '{1} {2} {3}' format: {
							 numbers first.
							 numbers second.
							 (run textOf: numbers) } ]
			 ifFalse: [ aNode tokenNamed: 'ID' ])
]
