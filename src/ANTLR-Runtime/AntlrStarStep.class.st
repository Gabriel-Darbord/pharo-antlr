"
I run a step any number of times.
"
Class {
	#name : 'AntlrStarStep',
	#superclass : 'AntlrLoopStep',
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'running' }
AntlrStarStep >> runOn: aParser [

	aParser state: state.
	aParser synchronize.
	[ self wantsMoreOf: aParser ] whileTrue: [ self iterateOn: aParser ]
]
