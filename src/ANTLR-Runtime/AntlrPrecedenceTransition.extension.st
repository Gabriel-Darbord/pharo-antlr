Extension { #name : 'AntlrPrecedenceTransition' }

{ #category : '*ANTLR-Runtime' }
AntlrPrecedenceTransition >> condition [

	^ AntlrPrecedenceCondition precedence: precedence
]

{ #category : '*ANTLR-Runtime' }
AntlrPrecedenceTransition >> follow: aConfiguration in: aSimulation depth: anInteger [
	"A precedence is about the rule of the decision, so it only counts there."

	anInteger = 0
		ifTrue: [ aSimulation require: self condition for: (aConfiguration at: target) depth: anInteger ]
		ifFalse: [ aSimulation close: (aConfiguration at: target) depth: anInteger ]
]
