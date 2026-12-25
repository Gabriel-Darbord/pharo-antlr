Extension { #name : 'AntlrActionTransition' }

{ #category : '*ANTLR-Runtime' }
AntlrActionTransition >> follow: aConfiguration in: aSimulation depth: anInteger [
	"A predicate behind an action may need what the action does, so from here on predicates are not asked."

	aSimulation close: (aConfiguration at: target) depth: aSimulation blindDepth
]
