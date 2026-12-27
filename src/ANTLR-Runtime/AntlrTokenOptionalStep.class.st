"
I run one of my alternatives, or none. The next token is enough for me to choose.
"
Class {
	#name : 'AntlrTokenOptionalStep',
	#superclass : 'AntlrTokenChoiceStep',
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'running' }
AntlrTokenOptionalStep >> runOn: aParser [

	| type |
	aParser state: state.
	aParser synchronize.
	type := aParser tokens nextType.
	looks with: steps do: [ :look :step | (look includes: type) ifTrue: [ ^ step runOn: aParser ] ]
]
