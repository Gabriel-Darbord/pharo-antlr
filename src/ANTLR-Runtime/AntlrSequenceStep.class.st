"
I run steps one after the other.
"
Class {
	#name : 'AntlrSequenceStep',
	#superclass : 'AntlrStep',
	#instVars : [
		'steps'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'running' }
AntlrSequenceStep >> runOn: aParser [

	steps do: [ :each | each runOn: aParser ]
]

{ #category : 'accessing' }
AntlrSequenceStep >> steps [

	^ steps
]

{ #category : 'accessing' }
AntlrSequenceStep >> steps: anObject [

	steps := anObject
]
