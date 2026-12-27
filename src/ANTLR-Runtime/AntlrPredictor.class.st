"
I choose the alternative that a parser takes at a decision. I read as many tokens ahead as needed, and I do not move the parser.

First I do not look at the rules around the decision. That is fast and nearly always enough, and what I learn is kept. When the alternatives stay in conflict, I start again with the full context. If they are still in conflict, the first alternative wins.

This is the algorithm ALL(*) of Terence Parr, Sam Harwell and Kathleen Fisher: https://www.antlr.org/papers/allstar-techreport.pdf

Internal representation
	automaton: the parser automaton, with the caches of all decisions
	number: my number among the predictors of the automaton. It tells which states I have met
	parser: the parser I work for
	simulation: goes through the network without context
	orderedSimulation: does the same where the order of the paths matters
	fullSimulation: goes through the network with the full context
	cache: the cache of the decision I am at
	start: the place of the next token of the parser
	mode: #ll, #sll to never look at the context, or #exactLL to read on until an ambiguity is certain
"
Class {
	#name : 'AntlrPredictor',
	#superclass : 'Object',
	#instVars : [
		'automaton',
		'parser',
		'simulation',
		'cache',
		'mode',
		'start',
		'fullSimulation',
		'orderedSimulation',
		'number'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'private' }
AntlrPredictor >> addChoicesTo: aState [
	"An alternative needs the conditions of all its configurations, unless it can go without one of them."

	| needed |
	needed := Array new: aState conflict highBit.
	aState configurations do: [ :each |
			needed
				at: each alternative
				put: ((needed at: each alternative) ifNil: [ each condition ] ifNotNil: [ :condition | condition or: each condition ]) ].
	(needed allSatisfy: [ :each | each isNil or: [ each isNone ] ]) ifTrue: [ ^ self ].
	aState choices: (Array streamContents: [ :stream |
			 needed doWithIndex: [ :condition :alternative | condition ifNotNil: [ stream nextPut: condition -> alternative ] ] ])
]

{ #category : 'private' }
AntlrPredictor >> alternativeEndedIn: aConfigurationSet failedAt: aPlace [
	"No alternative goes on with the token at aPlace. When one of them has come to the end of the rule before it, take it: the error is behind this rule."

	| valid others |
	valid := aConfigurationSet configurations select: [ :each | self holds: each condition ].
	(self firstEndedAmong: valid) ifNotNil: [ :alternative | ^ alternative ].
	others := aConfigurationSet configurations reject: [ :each | self holds: each condition ].
	^ (self firstEndedAmong: others) ifNil: [ self failAt: aPlace ]
]

{ #category : 'accessing' }
AntlrPredictor >> automaton [

	^ automaton
]

{ #category : 'initialization' }
AntlrPredictor >> automaton: anAutomaton [

	automaton := anAutomaton.
	number := anAutomaton nextPredictorNumber.
	simulation := AntlrSimulation new
		              automaton: anAutomaton;
		              stacks: anAutomaton stacks;
		              yourself.
	orderedSimulation := AntlrOrderedSimulation new
		                     automaton: anAutomaton;
		                     stacks: anAutomaton stacks;
		                     yourself.
	fullSimulation := AntlrSimulation new
		                  automaton: anAutomaton;
		                  predictor: self;
		                  yourself
]

{ #category : 'accessing' }
AntlrPredictor >> cache [

	^ cache
]

{ #category : 'full context' }
AntlrPredictor >> computeFullTargetOf: aState for: aTokenType in: aDecisionCache [
	"What depends on a predicate of the grammar is not kept, because the predicate can answer something else the next time."

	| configurations next |
	configurations := fullSimulation after: aState configurations over: aTokenType.
	next := fullSimulation isPathTooShort
		        ifTrue: [ automaton tooShort ]
		        ifFalse: [ configurations ifNil: [ automaton failure ] ifNotNil: [ self fullStateFor: configurations ] ].
	fullSimulation stacks forgetResults.
	fullSimulation hasAskedPredicate ifTrue: [ ^ next ].
	next configurations ifNotNil: [ next := aDecisionCache knownStateLike: next ].
	aState targetFor: aTokenType put: next.
	^ next
]

{ #category : 'private' }
AntlrPredictor >> computeStart [
	"The loop of a left-recursive rule has a start for each precedence. Without precedence in the way, it is one for all."

	| configurations |
	configurations := simulation startOf: cache on: automaton stacks root.
	simulation dependsOnOrder ifTrue: [ configurations := orderedSimulation startOf: cache on: automaton stacks root ].
	cache isPrecedenceDecision ifTrue: [ configurations := self filter: configurations ].
	^ cache startFor: parser precedence put: (cache knownStateLike: (self newStateFor: configurations))
]

{ #category : 'full context' }
AntlrPredictor >> computeStartOf: aDecisionCache under: aCallPath [

	| configurations state |
	configurations := fullSimulation startOf: aDecisionCache on: aCallPath stack.
	state := fullSimulation isPathTooShort
		         ifTrue: [ automaton tooShort ]
		         ifFalse: [ self newStateFor: configurations ].
	fullSimulation stacks forgetResults.
	^ fullSimulation hasAskedPredicate
		  ifTrue: [ state ]
		  ifFalse: [ aDecisionCache startFor: parser precedence put: state ]
]

{ #category : 'private' }
AntlrPredictor >> computeTargetOf: aState for: aTokenType [

	| configurations next conflicts |
	configurations := simulation
		                  decision: cache;
		                  after: aState configurations over: aTokenType.
	configurations ifNil: [
			aState targetFor: aTokenType put: automaton failure.
			^ automaton failure ].
	next := self newStateFor: configurations.
	configurations uniqueAlternative
		ifNotNil: [ :unique |
				next
					prediction: unique;
					conflict: (1 bitShift: unique - 1) ]
		ifNil: [
				conflicts := configurations conflictsBy: automaton stacks.
				(configurations isAtRuleStops or: [ configurations isConflictFinalFor: conflicts ]) ifTrue: [
						next
							needFullContext;
							conflict: configurations alternatives ] ].
	(next isFinal and: [ configurations hasConditions ]) ifTrue: [ self addChoicesTo: next ].
	next := cache knownStateLike: next.
	aState targetFor: aTokenType put: next.
	automaton stacks forgetResults.
	^ next
]

{ #category : 'private' }
AntlrPredictor >> failAt: aPlace [
	"Tell that no alternative goes with the tokens from the start to aPlace."

	AntlrNoViableAlternative new
		parser: parser startToken: (parser tokens visibleAt: start) token: (parser tokens visibleAt: aPlace);
		signal
]

{ #category : 'private' }
AntlrPredictor >> filter: aConfigurationSet [
	"The first alternative of the loop is one more operator. Drop the operators that the precedence does not allow. Then drop the way out of the loop where it only leads to the same operator in a rule further out: that would give a second tree for the same text."

	| result operators |
	result := AntlrConfigurationSet new
		          stacks: automaton stacks;
		          yourself.
	operators := Dictionary new.
	aConfigurationSet do: [ :each |
			each alternative = 1 ifTrue: [
					(each condition afterPrecedenceOf: parser) ifNotNil: [ :condition |
							operators at: each state put: each stack.
							result add: (each at: each state condition: (automaton knownConditionLike: condition)) ] ] ].
	aConfigurationSet do: [ :each |
			(each alternative = 1 or: [ each isFilterExempt not and: [ (operators at: each state ifAbsent: [ nil ]) == each stack ] ])
				ifFalse: [ result add: each ] ].
	^ result
]

{ #category : 'private' }
AntlrPredictor >> firstEndedAmong: configurations [
	"Answer the first alternative with which the rule of the decision can end, or nil."

	| ended |
	ended := configurations select: [ :each | each endsDecisionRule ].
	ended ifEmpty: [ ^ nil ].
	^ ended min: [ :each | each alternative ]
]

{ #category : 'full context' }
AntlrPredictor >> fullStateFor: configurations [
	"The state is final when one alternative is left, or when more tokens would not help. In the last case it has the alternatives in conflict."

	| state conflicts |
	state := self newStateFor: configurations.
	configurations uniqueAlternative ifNotNil: [ :unique |
			^ state
				  prediction: unique;
				  yourself ].
	conflicts := configurations conflictsBy: fullSimulation stacks.
	(self isAmbiguous: conflicts) ifTrue: [
			state
				prediction: conflicts first lowBit;
				conflict: configurations alternatives ].
	^ state
]

{ #category : 'testing' }
AntlrPredictor >> holds: aCondition [
	"The parser stands before the first token of the decision, so this can be asked at any time."

	^ aCondition holdsFor: parser in: parser context
]

{ #category : 'initialization' }
AntlrPredictor >> initialize [

	super initialize.
	mode := #ll
]

{ #category : 'testing' }
AntlrPredictor >> isAmbiguous: conflicts [
	"Answer whether more tokens would not help any more: the first alternative of each conflict is the same. To be exact, all the conflicts must be the same."

	mode = #exactLL ifTrue: [
		^ (self isSingle: conflicts first) not and: [ conflicts allSatisfy: [ :each | each = conflicts first ] ] ].
	^ conflicts allSatisfy: [ :each | each lowBit = conflicts first lowBit ]
]

{ #category : 'private' }
AntlrPredictor >> isSingle: alternatives [
	"Answer whether the number has exactly one bit."

	^ alternatives > 0 and: [ alternatives isPowerOfTwo ]
]

{ #category : 'accessing' }
AntlrPredictor >> mode [

	^ mode
]

{ #category : 'accessing' }
AntlrPredictor >> mode: anObject [

	mode := anObject
]

{ #category : 'computing' }
AntlrPredictor >> newStateFor: configurations [

	^ AntlrPredictionState new
		  configurations: configurations maxTokenType: automaton maxTokenType;
		  yourself
]

{ #category : 'accessing' }
AntlrPredictor >> parser [

	^ parser
]

{ #category : 'accessing' }
AntlrPredictor >> parser: anObject [

	parser := anObject
]

{ #category : 'private' }
AntlrPredictor >> possibleAmong: choices [
	"Answer a bit for each alternative with a condition that is true."

	^ choices inject: 0 into: [ :bits :each |
			  (self holds: each key)
				  ifTrue: [ bits bitOr: (1 bitShift: each value - 1) ]
				  ifFalse: [ bits ] ]
]

{ #category : 'predicting' }
AntlrPredictor >> predict: aDecisionNumber [
	"Answer the number of the alternative to take, from 1. Signal an AntlrNoViableAlternative when no alternative goes with the next tokens."

	| state next tokens place type |
	cache := automaton cacheAt: aDecisionNumber.
	tokens := parser tokens.
	start := place := tokens position.
	state := ((cache startFor: parser precedence) ifNil: [ self computeStart ]) variantMetBy: number.
	type := tokens typeAt: place.
	[
		next := (state targetFor: type) ifNil: [ self computeTargetOf: state for: type ].
		next prediction isNil ] whileTrue: [
			state := next variantMetBy: number.
			type = -1 ifFalse: [
					place := place + 1.
					type := tokens typeAt: place ] ].
	next prediction > 0 ifTrue: [ ^ next prediction ].
	next == automaton failure ifTrue: [ ^ self alternativeEndedIn: state configurations failedAt: place ].
	^ self settle: next at: place
]

{ #category : 'full context' }
AntlrPredictor >> predictInFullContext: aPlace [
	"The rules around the decision tell what can come behind it. Take as many of them as it needs. Each time that it was not enough, take twice as many, because each time the tokens are read again."

	| path node more |
	parser decision: cache state needsFullContextFrom: start to: aPlace.
	automaton limitFullContexts.
	fullSimulation beFull.
	path := automaton callPathFor: mode.
	node := parser context.
	more := 1.
	[
		(self predictUnder: path) ifNotNil: [ :alternative | ^ alternative ].
		more timesRepeat: [
				node ifNotNil: [
						| returnState |
						returnState := node invokingState >= 0 ifTrue: [
							               (automaton network stateAt: node invokingState) firstTransition followState number ].
						path := path pathTo: returnState in: automaton fullStacks.
						node := returnState ifNotNil: [ node parent ] ] ].
		more := more * 2 ] repeat
]

{ #category : 'full context' }
AntlrPredictor >> predictUnder: aCallPath [
	"Read the tokens again with the calls that aCallPath knows. Answer nil when it takes more of them."

	| full state next tokens place type |
	full := automaton fullCacheAt: cache number under: aCallPath precedence: parser precedence.
	state := (full startFor: parser precedence) ifNil: [ self computeStartOf: full under: aCallPath ].
	state == automaton tooShort ifTrue: [ ^ nil ].
	tokens := parser tokens.
	place := start.
	[
		type := tokens typeAt: place.
		next := (state targetFor: type) ifNil: [ self computeFullTargetOf: state for: type in: full ].
		next prediction isNil ] whileTrue: [
			state := next.
			type = -1 ifFalse: [ place := place + 1 ] ].
	next == automaton tooShort ifTrue: [ ^ nil ].
	next == automaton failure ifTrue: [ ^ self alternativeEndedIn: state configurations failedAt: place ].
	self reportFull: next at: place.
	^ next prediction
]

{ #category : 'full context' }
AntlrPredictor >> reportFull: aState at: aPlace [

	aState conflict ifNil: [ parser decision: cache state neededContextFrom: start to: aPlace ] ifNotNil: [ :alternatives |
			parser
				decision: cache state
				isAmbiguous: alternatives
				from: start
				to: aPlace
				seenAt: aPlace
				isExact: mode = #exactLL ]
]

{ #category : 'private' }
AntlrPredictor >> settle: aState at: aPlace [
	"The tokens did not decide. Ask the conditions, and look at the rules around the decision if this is not enough."

	| possible |
	possible := aState conflict.
	aState choices ifNotNil: [ :choices |
			possible := self possibleAmong: choices.
			(self isSingle: possible) ifTrue: [ ^ possible lowBit ] ].
	(aState isFullContextNeeded and: [ mode ~= #sll ]) ifTrue: [ ^ self predictInFullContext: aPlace ].
	aState choices ifNil: [ ^ possible lowBit ].
	possible = 0 ifTrue: [ self failAt: start ].
	parser
		decision: cache state
		isAmbiguous: possible
		from: start
		to: aPlace
		seenAt: start
		isExact: false.
	^ possible lowBit
]

{ #category : 'accessing' }
AntlrPredictor >> simulation [

	^ simulation
]
