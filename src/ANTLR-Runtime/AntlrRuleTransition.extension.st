Extension { #name : 'AntlrRuleTransition' }

{ #category : '*ANTLR-Runtime' }
AntlrRuleTransition >> follow: aConfiguration in: aSimulation depth: anInteger [
	"Behind the rule of the decision, the depth stays below 0."

	aSimulation
		close: (aConfiguration at: target stack: (aConfiguration stack pushReturnTo: followState number))
		depth: (anInteger >= 0
				 ifTrue: [ anInteger + 1 ]
				 ifFalse: [ anInteger ])
]
