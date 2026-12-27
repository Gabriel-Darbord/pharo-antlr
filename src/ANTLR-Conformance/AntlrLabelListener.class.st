"
I print the alternatives of the left-recursive rule e, which have labels.
"
Class {
	#name : 'AntlrLabelListener',
	#superclass : 'AntlrDescriptorListener',
	#category : 'ANTLR-Conformance-Descriptors',
	#package : 'ANTLR-Conformance',
	#tag : 'Descriptors'
}

{ #category : 'events' }
AntlrLabelListener >> exitCall: aNode [
	"Java prints a node as the states of the calls that lead to it."

	run writeLine: (String streamContents: [ :stream |
				 stream << (aNode childNamed: 'e') start text << ' ['.
				 (Array streamContents: [ :states | (aNode childNamed: 'eList') callersDo: [ :each | states nextPut: each ] ])
					 do: [ :each | stream print: each ]
					 separatedBy: [ stream space ].
				 stream << ']' ])
]

{ #category : 'events' }
AntlrLabelListener >> exitInt: aNode [

	run writeLine: (aNode tokenNamed: 'INT') text
]
