"
I match any token but the end.
"
Class {
	#name : 'AntlrWildcardStep',
	#superclass : 'AntlrElementStep',
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'running' }
AntlrWildcardStep >> runOn: aParser [

	aParser state: state.
	^ aParser matchAny
]
