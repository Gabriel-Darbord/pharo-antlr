"
I am the loop over the operators of a left-recursive rule.
"
Class {
	#name : 'AntlrOperatorLoopStep',
	#superclass : 'AntlrStarStep',
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'running' }
AntlrOperatorLoopStep >> iterateOn: aParser [

	aParser tellExit.
	super iterateOn: aParser
]

{ #category : 'running' }
AntlrOperatorLoopStep >> runOn: aParser [
	"The first operand is complete."

	aParser context stop: aParser tokens previous.
	super runOn: aParser
]
