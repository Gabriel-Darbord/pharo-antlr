"
I match one token.
"
Class {
	#name : 'AntlrTokenStep',
	#superclass : 'AntlrElementStep',
	#instVars : [
		'type'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'running' }
AntlrTokenStep >> runOn: aParser [

	aParser state: state.
	^ aParser match: type
]

{ #category : 'accessing' }
AntlrTokenStep >> type [

	^ type
]

{ #category : 'accessing' }
AntlrTokenStep >> type: anObject [

	type := anObject
]
