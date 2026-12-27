"
I consume one symbol between two bounds.

Internal representation
	from: the first symbol I accept
	to: the last symbol I accept
"
Class {
	#name : 'AntlrRangeTransition',
	#superclass : 'AntlrTransition',
	#instVars : [
		'from',
		'to'
	],
	#category : 'ANTLR-Network-Transitions',
	#package : 'ANTLR-Network',
	#tag : 'Transitions'
}

{ #category : 'testing' }
AntlrRangeTransition >> canBeMerged [

	^ true
]

{ #category : 'accessing' }
AntlrRangeTransition >> from [

	^ from
]

{ #category : 'accessing' }
AntlrRangeTransition >> from: anObject [

	from := anObject
]

{ #category : 'testing' }
AntlrRangeTransition >> isEpsilon [

	^ false
]

{ #category : 'accessing' }
AntlrRangeTransition >> labelSet [

	^ AntlrIntervalSet from: from to: to
]

{ #category : 'testing' }
AntlrRangeTransition >> matches: aSymbol upTo: aMaximum [

	^ aSymbol between: from and: to
]

{ #category : 'accessing' }
AntlrRangeTransition >> to [

	^ to
]

{ #category : 'accessing' }
AntlrRangeTransition >> to: anObject [

	to := anObject
]

{ #category : 'accessing' }
AntlrRangeTransition >> typeCode [

	^ 2
]

{ #category : 'accessing' }
AntlrRangeTransition >> values [

	^ from = -1
		  ifTrue: [ { 0. to. 1 } ]
		  ifFalse: [ { from. to. 0 } ]
]
