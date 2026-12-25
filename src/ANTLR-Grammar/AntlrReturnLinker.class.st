"
I turn the network that the analysis of a grammar uses into the one that the lexer and the parser run on.

	AntlrReturnLinker new link: aNetwork

In the first one, the end of a rule leads to what can follow it, and to the end of the input. In the second one it leads back to the state after each call. I do what the deserializer of an ANTLR runtime does, in the same order, because the order of the transitions decides which alternative wins.
"
Class {
	#name : 'AntlrReturnLinker',
	#superclass : 'Object',
	#instVars : [
		'network'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'linking' }
AntlrReturnLinker >> addReturnOf: aCall [

	| isOutermost |
	isOutermost := (network ruleStarts at: aCall ruleIndex + 1) isLeftRecursive and: [ aCall precedence = 0 ].
	(network ruleStops at: aCall ruleIndex + 1) addTransition: ((AntlrEpsilonTransition to: aCall followState)
			 outermostPrecedenceReturn: (isOutermost
					  ifTrue: [ aCall ruleIndex ]
					  ifFalse: [ -1 ]);
			 yourself)
]

{ #category : 'testing' }
AntlrReturnLinker >> isLoopOfLeftRecursiveRule: aLoopEntry [
	"The loop over the operators of a left-recursive rule is the one behind which the rule ends."

	| end |
	(network ruleStarts at: aLoopEntry ruleIndex + 1) isLeftRecursive ifFalse: [ ^ false ].
	end := aLoopEntry transitions last target.
	^ end isLoopEnd and: [ end epsilonOnly and: [ end firstTransition target isRuleStop ] ]
]

{ #category : 'linking' }
AntlrReturnLinker >> link: aNetwork [

	network := aNetwork.
	network ruleStops do: [ :each | each transitions: #(  ) ].
	network states do: [ :each |
		each transitions select: [ :transition | transition isRule ] thenDo: [ :call | self addReturnOf: call ] ].
	network states
		select: [ :each | each isStarLoopEntry and: [ self isLoopOfLeftRecursiveRule: each ] ]
		thenDo: [ :each | each isPrecedenceDecision: true ]
]
