"
I run a step at least once.
"
Class {
	#name : 'AntlrPlusStep',
	#superclass : 'AntlrLoopStep',
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'running' }
AntlrPlusStep >> runOn: aParser [

	aParser state: state.
	aParser synchronize.
	[
		self iterateOn: aParser.
		self wantsMoreOf: aParser ] whileTrue
]
