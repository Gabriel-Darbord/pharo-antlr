"
I run an action.
"
Class {
	#name : 'AntlrActionStep',
	#superclass : 'AntlrStep',
	#instVars : [
		'block'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrActionStep >> block [

	^ block
]

{ #category : 'accessing' }
AntlrActionStep >> block: anObject [

	block := anObject
]

{ #category : 'running' }
AntlrActionStep >> runOn: aParser [

	block cull: aParser cull: aParser context
]
