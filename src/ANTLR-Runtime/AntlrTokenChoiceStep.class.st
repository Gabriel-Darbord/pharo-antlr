"
The next token is enough for me to choose.

Internal representation
	looks: the token types that each alternative can begin with
"
Class {
	#name : 'AntlrTokenChoiceStep',
	#superclass : 'AntlrChoiceStep',
	#instVars : [
		'looks'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrTokenChoiceStep >> looks [

	^ looks
]

{ #category : 'accessing' }
AntlrTokenChoiceStep >> looks: anObject [

	looks := anObject
]

{ #category : 'running' }
AntlrTokenChoiceStep >> runOn: aParser [

	| type |
	aParser state: state.
	aParser synchronize.
	type := aParser tokens nextType.
	looks with: steps do: [ :look :step | (look includes: type) ifTrue: [ ^ step runOn: aParser ] ].
	AntlrNoViableAlternative new
		parser: aParser;
		signal
]
