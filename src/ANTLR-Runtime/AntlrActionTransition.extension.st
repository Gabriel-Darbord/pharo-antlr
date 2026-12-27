Extension { #name : 'AntlrActionTransition' }

{ #category : '*ANTLR-Runtime' }
AntlrActionTransition >> follow: aConfiguration in: aSimulation depth: anInteger [

	aSimulation closeBehindAction: (aConfiguration at: target)
]
