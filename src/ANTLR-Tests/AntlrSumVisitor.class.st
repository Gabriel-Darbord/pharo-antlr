"
I compute sums, for the tests of visitors.
"
Class {
	#name : 'AntlrSumVisitor',
	#superclass : 'AntlrTreeVisitor',
	#category : 'ANTLR-Tests-Runtime',
	#package : 'ANTLR-Tests',
	#tag : 'Runtime'
}

{ #category : 'visiting' }
AntlrSumVisitor >> visitE: aNode [
	"The alternatives whose label has no method."

	^ aNode label
]

{ #category : 'visiting' }
AntlrSumVisitor >> visitNumber: aNode [

	^ (aNode tokenNamed: 'INT') text asInteger
]

{ #category : 'visiting' }
AntlrSumVisitor >> visitSum: aNode [

	^ aNode rules inject: 0 into: [ :sum :each | sum + (self visit: each) ]
]
