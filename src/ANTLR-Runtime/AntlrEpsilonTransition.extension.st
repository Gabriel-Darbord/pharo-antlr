Extension { #name : 'AntlrEpsilonTransition' }

{ #category : '*ANTLR-Runtime' }
AntlrEpsilonTransition >> follow: aConfiguration in: aSimulation depth: anInteger [

	aSimulation close: (aConfiguration at: target) depth: anInteger
]
