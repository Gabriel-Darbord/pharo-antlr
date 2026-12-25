"
I match one token of a set.

Internal representation
	transition: knows the set
"
Class {
	#name : 'AntlrSetStep',
	#superclass : 'AntlrElementStep',
	#instVars : [
		'transition'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'running' }
AntlrSetStep >> runOn: aParser [

	aParser state: state.
	^ aParser matchAnyOf: transition
]

{ #category : 'accessing' }
AntlrSetStep >> transition [

	^ transition
]

{ #category : 'accessing' }
AntlrSetStep >> transition: anObject [

	transition := anObject
]
