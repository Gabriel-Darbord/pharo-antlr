"
The next token is enough for me to know whether to go on.

Internal representation
	look: the token types that an iteration can begin with
"
Class {
	#name : 'AntlrTokenPlusStep',
	#superclass : 'AntlrPlusStep',
	#instVars : [
		'look'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrTokenPlusStep >> look [

	^ look
]

{ #category : 'accessing' }
AntlrTokenPlusStep >> look: anObject [

	look := anObject
]

{ #category : 'running' }
AntlrTokenPlusStep >> wantsMoreOf: aParser [

	^ look includes: aParser tokens nextType
]
