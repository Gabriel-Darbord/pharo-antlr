"
I print the nodes below the rule a.
"
Class {
	#name : 'AntlrRuleGetterListener',
	#superclass : 'AntlrDescriptorListener',
	#category : 'ANTLR-Conformance-Descriptors',
	#package : 'ANTLR-Conformance',
	#tag : 'Descriptors'
}

{ #category : 'events' }
AntlrRuleGetterListener >> exitA: aNode [

	run writeLine: (String streamContents: [ :stream |
				 aNode rules do: [ :each | stream << each start text ] separatedBy: [ stream space ].
				 aNode children size = 2 ifTrue: [ stream << ' ' << aNode rules first start text ] ])
]
