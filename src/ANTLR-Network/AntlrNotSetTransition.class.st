"
I consume one symbol that is not in my set.
"
Class {
	#name : 'AntlrNotSetTransition',
	#superclass : 'AntlrSetTransition',
	#category : 'ANTLR-Network-Transitions',
	#package : 'ANTLR-Network',
	#tag : 'Transitions'
}

{ #category : 'testing' }
AntlrNotSetTransition >> canBeMerged [

	^ false
]

{ #category : 'matching' }
AntlrNotSetTransition >> labelSetUpTo: aMaximum [

	^ set complementFrom: 1 to: aMaximum
]

{ #category : 'testing' }
AntlrNotSetTransition >> matches: aSymbol upTo: aMaximum [

	^ (aSymbol between: 0 and: aMaximum) and: [ (set includes: aSymbol) not ]
]

{ #category : 'accessing' }
AntlrNotSetTransition >> typeCode [

	^ 8
]
