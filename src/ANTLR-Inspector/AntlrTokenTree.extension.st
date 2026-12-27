Extension { #name : 'AntlrTokenTree' }

{ #category : '*ANTLR-Inspector' }
AntlrTokenTree >> inspectorName [

	^ parent rule vocabulary displayNameAt: token type
]
