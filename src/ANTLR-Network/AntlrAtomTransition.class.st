"
I consume one given symbol.

Internal representation
	label: the token type or the code point I consume
"
Class {
	#name : 'AntlrAtomTransition',
	#superclass : 'AntlrTransition',
	#instVars : [
		'label'
	],
	#category : 'ANTLR-Network-Transitions',
	#package : 'ANTLR-Network',
	#tag : 'Transitions'
}

{ #category : 'testing' }
AntlrAtomTransition >> canBeMerged [

	^ true
]

{ #category : 'testing' }
AntlrAtomTransition >> isEpsilon [

	^ false
]

{ #category : 'accessing' }
AntlrAtomTransition >> label [

	^ label
]

{ #category : 'accessing' }
AntlrAtomTransition >> label: anObject [

	label := anObject
]

{ #category : 'accessing' }
AntlrAtomTransition >> labelSet [

	^ AntlrIntervalSet with: label
]

{ #category : 'testing' }
AntlrAtomTransition >> matches: aSymbol upTo: aMaximum [

	^ aSymbol = label
]

{ #category : 'accessing' }
AntlrAtomTransition >> typeCode [

	^ 5
]

{ #category : 'accessing' }
AntlrAtomTransition >> values [

	^ label = -1
		  ifTrue: [ #( 0 0 1 ) ]
		  ifFalse: [ { label. 0. 0 } ]
]
