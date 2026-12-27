"
I consume any symbol.
"
Class {
	#name : 'AntlrWildcardTransition',
	#superclass : 'AntlrTransition',
	#category : 'ANTLR-Network-Transitions',
	#package : 'ANTLR-Network',
	#tag : 'Transitions'
}

{ #category : 'testing' }
AntlrWildcardTransition >> isEpsilon [

	^ false
]

{ #category : 'matching' }
AntlrWildcardTransition >> labelSetUpTo: aMaximum [

	^ AntlrIntervalSet from: 1 to: aMaximum
]

{ #category : 'testing' }
AntlrWildcardTransition >> matches: aSymbol upTo: aMaximum [

	^ aSymbol between: 0 and: aMaximum
]

{ #category : 'accessing' }
AntlrWildcardTransition >> typeCode [

	^ 9
]
