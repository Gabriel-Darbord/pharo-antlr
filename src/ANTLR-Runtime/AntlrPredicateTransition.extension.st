Extension { #name : 'AntlrPredicateTransition' }

{ #category : '*ANTLR-Runtime' }
AntlrPredicateTransition >> condition [

	^ AntlrPredicateCondition new
		  predicateIndex: predicateIndex;
		  isContextDependent: isContextDependent;
		  yourself
]

{ #category : '*ANTLR-Runtime' }
AntlrPredicateTransition >> follow: aConfiguration in: aSimulation depth: anInteger [
	"A predicate that needs the node of its rule can only be asked in the rule of the decision."

	((aSimulation asksPredicatesAt: anInteger) and: [ isContextDependent not or: [ anInteger = 0 ] ])
		ifTrue: [ aSimulation require: self condition for: (aConfiguration at: target) depth: anInteger ]
		ifFalse: [ aSimulation close: (aConfiguration at: target) depth: anInteger ]
]
