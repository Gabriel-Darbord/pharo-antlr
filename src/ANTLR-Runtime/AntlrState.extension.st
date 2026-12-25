Extension { #name : 'AntlrState' }

{ #category : '*ANTLR-Runtime' }
AntlrState >> follow: aConfiguration in: aSimulation depth: anInteger [
	"The way without a token ends here, or I need more work than to go on to my targets."

	| here |
	here := aConfiguration at: self.
	self isRuleStop ifTrue: [ ^ aSimulation leaveRule: here depth: anInteger ].
	self isPrecedenceDecision ifTrue: [ ^ aSimulation followLoop: here depth: anInteger ].
	aSimulation arriveAt: here depth: anInteger
]
