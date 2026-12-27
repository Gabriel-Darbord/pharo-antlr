"
I consume one symbol of a set.

Internal representation
	set: the symbols I accept, an AntlrIntervalSet
"
Class {
	#name : 'AntlrSetTransition',
	#superclass : 'AntlrTransition',
	#instVars : [
		'set'
	],
	#category : 'ANTLR-Network-Transitions',
	#package : 'ANTLR-Network',
	#tag : 'Transitions'
}

{ #category : 'testing' }
AntlrSetTransition >> canBeMerged [

	^ true
]

{ #category : 'testing' }
AntlrSetTransition >> isEpsilon [

	^ false
]

{ #category : 'testing' }
AntlrSetTransition >> isSetLabel [

	^ true
]

{ #category : 'accessing' }
AntlrSetTransition >> labelSet [

	^ set
]

{ #category : 'testing' }
AntlrSetTransition >> matches: aSymbol upTo: aMaximum [

	^ set includes: aSymbol
]

{ #category : 'accessing' }
AntlrSetTransition >> set [

	^ set
]

{ #category : 'accessing' }
AntlrSetTransition >> set: anObject [

	set := anObject
]

{ #category : 'accessing' }
AntlrSetTransition >> typeCode [

	^ 7
]
