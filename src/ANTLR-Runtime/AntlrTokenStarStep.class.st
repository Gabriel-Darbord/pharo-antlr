"
The next token is enough for me to know whether to go on.

Internal representation
	look: the token types that an iteration can begin with
"
Class {
	#name : 'AntlrTokenStarStep',
	#superclass : 'AntlrStarStep',
	#instVars : [
		'look'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrTokenStarStep >> look [

	^ look
]

{ #category : 'accessing' }
AntlrTokenStarStep >> look: anObject [

	look := anObject
]

{ #category : 'running' }
AntlrTokenStarStep >> wantsMoreOf: aParser [

	^ look includes: aParser tokens nextType
]
