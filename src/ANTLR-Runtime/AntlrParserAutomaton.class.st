"
I am the part of a parser that is the same for every text: the network, and what the predictions have learnt.

Internal representation
	network: the network of the grammar
	caches: a cache for each decision
	looks: for each state, what can come next inside its rule
	conditions: the conditions that were met, each one as its own key
	stacks: makes the stacks of the predictions without context
	predicates: the blocks of the predicates, by their number
	actions: the blocks of the actions, by their number
	maxTokenType: the greatest token type
	analyzer: finds what can come next
	failure: the prediction state after a token that cannot come
	tooShort: the prediction state that says that more of the calls must be known
	fullStacks: makes the stacks of the predictions in full context
	callPaths: the path with no call, for each prediction mode
	fullCount: how many caches there are for full contexts
	predictorCount: how many predictors have used me
	closures: for each state, what can be reached from it in its rule without a condition
	ranks: for each rule, a number that is smaller than those of the rules it can begin with
	loops: for each rule, the loop over its operators when it is left-recursive
	loopReturns: for each state, whether a call that returns there goes straight back to this loop
"
Class {
	#name : 'AntlrParserAutomaton',
	#superclass : 'Object',
	#instVars : [
		'network',
		'caches',
		'looks',
		'conditions',
		'stacks',
		'predicates',
		'actions',
		'maxTokenType',
		'analyzer',
		'failure',
		'fullStacks',
		'callPaths',
		'closures',
		'tooShort',
		'fullCount',
		'ranks',
		'loops',
		'loopReturns',
		'predictorCount'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'accessing' }
AntlrParserAutomaton class >> maxFullContexts [
	"Answer how many decisions in their full context are kept. For the largest grammars one of them takes up to 200 kilobytes, so this stays below a gigabyte."

	^ 4000
]

{ #category : 'accessing' }
AntlrParserAutomaton >> actions [

	^ actions
]

{ #category : 'accessing' }
AntlrParserAutomaton >> actions: anObject [

	actions := anObject
]

{ #category : 'private' }
AntlrParserAutomaton >> addClosureOf: aState to: aStream seen: states [

	(states includes: aState) ifTrue: [ ^ self ].
	states add: aState.
	(aState isRuleStop or: [ aState isPrecedenceDecision or: [ aState epsilonOnly not ] ]) ifTrue: [ ^ aStream nextPut: aState ].
	aState transitions do: [ :each |
			each isPlainEpsilon
				ifTrue: [ self addClosureOf: each target to: aStream seen: states ]
				ifFalse: [ aStream nextPut: each ] ]
]

{ #category : 'accessing' }
AntlrParserAutomaton >> analyzer [

	^ analyzer
]

{ #category : 'accessing' }
AntlrParserAutomaton >> cacheAt: aDecisionNumber [

	^ caches at: aDecisionNumber + 1
]

{ #category : 'accessing' }
AntlrParserAutomaton >> caches [

	^ caches
]

{ #category : 'accessing' }
AntlrParserAutomaton >> callPathFor: aPredictionMode [
	"Answer the path with no call. To find out if an ambiguity is exact takes other states than the usual ones, so each mode has its own."

	^ callPaths at: aPredictionMode ifAbsentPut: [
			  AntlrCallPath new
				  stack: fullStacks unknown returnStates: #(  );
				  yourself ]
]

{ #category : 'accessing' }
AntlrParserAutomaton >> callPaths [

	^ callPaths
]

{ #category : 'accessing' }
AntlrParserAutomaton >> closureAt: aState [
	"Answer what can be reached from a state in the same rule without a condition: states that need more work, and transitions that do."

	^ (closures at: aState number + 1) ifNil: [
			  closures
				  at: aState number + 1
				  put: (Array streamContents: [ :stream | self addClosureOf: aState to: stream seen: IdentitySet new ]) ]
]

{ #category : 'accessing' }
AntlrParserAutomaton >> closures [

	^ closures
]

{ #category : 'private' }
AntlrParserAutomaton >> collectLoops [

	loops := Array new: network ruleStarts size.
	network states do: [ :each | each isPrecedenceDecision ifTrue: [ loops at: each ruleIndex + 1 put: each ] ].
	loopReturns := Array new: network states size
]

{ #category : 'accessing' }
AntlrParserAutomaton >> conditions [

	^ conditions
]

{ #category : 'accessing' }
AntlrParserAutomaton >> failure [

	^ failure
]

{ #category : 'caching' }
AntlrParserAutomaton >> forget [
	"Start again, as if no text was ever read. This frees the memory of what was learnt."

	stacks := AntlrStackMerger new.
	caches := network decisions
		          collect: [ :each |
				          AntlrDecisionCache new
					          state: each;
					          yourself ]
		          as: Array.
	self forgetFullContexts
]

{ #category : 'caching' }
AntlrParserAutomaton >> forgetFullContexts [

	fullStacks := AntlrStackMerger new
		              isRootWildcard: false;
		              yourself.
	callPaths := Dictionary new.
	fullCount := 0
]

{ #category : 'accessing' }
AntlrParserAutomaton >> fullCacheAt: aDecisionNumber under: aCallPath precedence: anInteger [
	"Answer what is known of a decision when these are the rules around it. ANTLR computes this every time again. But the parts of a text that are alike come with the same rules around them, so it pays to keep it."

	^ aCallPath cacheAt: (aDecisionNumber bitShift: 12) + anInteger ifAbsentPut: [
			  fullCount := fullCount + 1.
			  AntlrDecisionCache new
				  state: (self cacheAt: aDecisionNumber) state;
				  yourself ]
]

{ #category : 'accessing' }
AntlrParserAutomaton >> fullCount [

	^ fullCount
]

{ #category : 'accessing' }
AntlrParserAutomaton >> fullStacks [

	^ fullStacks
]

{ #category : 'initialization' }
AntlrParserAutomaton >> initialize [

	super initialize.
	conditions := Dictionary new.
	stacks := AntlrStackMerger new.
	self knownConditionLike: AntlrNoCondition new
]

{ #category : 'testing' }
AntlrParserAutomaton >> isWayFrom: aState toLoop: aLoopState through: aBlockEnd [
	"Answer whether nothing but the end of the operator is between the state and the loop of the same rule."

	| next |
	(aState transitions size = 1 and: [ aState transitions first isEpsilon ]) ifFalse: [ ^ false ].
	aState == aBlockEnd ifTrue: [ ^ true ].
	next := aState transitions first target.
	(aState isBlockEnd and: [ next == aLoopState ]) ifTrue: [ ^ true ].
	next == aBlockEnd ifTrue: [ ^ true ].
	^ next isBlockEnd and: [
		  next transitions size = 1 and: [ next transitions first isEpsilon and: [ next transitions first target == aLoopState ] ] ]
]

{ #category : 'accessing' }
AntlrParserAutomaton >> knownConditionLike: aCondition [
	"Answer the condition that is equal to this one and has a number."

	^ conditions at: aCondition ifAbsentPut: [
			  aCondition number: conditions size.
			  aCondition ]
]

{ #category : 'caching' }
AntlrParserAutomaton >> limitFullContexts [
	"There can be a cache for each way to call the rules, and there is no end of ways. So start again from time to time."

	fullCount > self class maxFullContexts ifTrue: [ self forgetFullContexts ]
]

{ #category : 'accessing' }
AntlrParserAutomaton >> lookAfterCallAt: aStateNumber [
	"Answer what can come after the rule that is called at a state."

	^ self lookAt: (network stateAt: aStateNumber) firstTransition followState
]

{ #category : 'accessing' }
AntlrParserAutomaton >> lookAt: aState [
	"Answer what can come next, up to the end of the rule."

	^ (looks at: aState number + 1) ifNil: [ looks at: aState number + 1 put: (analyzer lookFrom: aState to: nil) ]
]

{ #category : 'accessing' }
AntlrParserAutomaton >> looks [

	^ looks
]

{ #category : 'accessing' }
AntlrParserAutomaton >> looks: anObject [

	looks := anObject
]

{ #category : 'accessing' }
AntlrParserAutomaton >> loopOf: aRuleIndex [
	"Answer the loop over the operators of a left-recursive rule, or nil for another rule."

	^ loops at: aRuleIndex + 1
]

{ #category : 'accessing' }
AntlrParserAutomaton >> maxTokenType [

	^ maxTokenType
]

{ #category : 'accessing' }
AntlrParserAutomaton >> maxTokenType: anObject [

	maxTokenType := anObject
]

{ #category : 'accessing' }
AntlrParserAutomaton >> network [

	^ network
]

{ #category : 'initialization' }
AntlrParserAutomaton >> network: aNetwork [

	network := aNetwork.
	maxTokenType := aNetwork maxTokenType.
	analyzer := AntlrLookAnalyzer new
		            network: aNetwork;
		            yourself.
	looks := Array new: aNetwork states size.
	closures := Array new: aNetwork states size.
	predictorCount := 0.
	self collectLoops.
	failure := AntlrPredictionState new
		           prediction: 0;
		           yourself.
	tooShort := AntlrPredictionState new
		            prediction: 0;
		            yourself.
	self forget
]

{ #category : 'caching' }
AntlrParserAutomaton >> nextPredictorNumber [
	"Each predictor has a number of its own, so that it can tell which states it has met."

	^ predictorCount := predictorCount + 1
]

{ #category : 'accessing' }
AntlrParserAutomaton >> noCondition [

	^ self knownConditionLike: AntlrNoCondition new
]

{ #category : 'accessing' }
AntlrParserAutomaton >> predicates [

	^ predicates
]

{ #category : 'accessing' }
AntlrParserAutomaton >> predicates: anObject [

	predicates := anObject
]

{ #category : 'accessing' }
AntlrParserAutomaton >> rankAt: aRuleIndex [
	"Answer a number that is smaller for a rule than for the rules it can begin with."

	ranks ifNil: [ self rankRules ].
	^ ranks at: aRuleIndex + 1
]

{ #category : 'private' }
AntlrParserAutomaton >> rankFrom: aRuleStart next: anInteger [

	| next |
	(ranks at: aRuleStart ruleIndex + 1) ifNotNil: [ ^ anInteger ].
	ranks at: aRuleStart ruleIndex + 1 put: 0.
	next := anInteger.
	(self closureAt: aRuleStart) do: [ :each | each isRule ifTrue: [ next := self rankFrom: each target next: next ] ].
	ranks at: aRuleStart ruleIndex + 1 put: next.
	^ next - 1
]

{ #category : 'private' }
AntlrParserAutomaton >> rankRules [
	"A rule gets its number after all the rules that it can begin with, counted down."

	| next |
	ranks := Array new: network ruleStarts size.
	next := ranks size.
	network ruleStarts do: [ :each | next := self rankFrom: each next: next ]
]

{ #category : 'testing' }
AntlrParserAutomaton >> returnsToLoopAt: aStateNumber [
	"Answer whether nothing but the end of an operator is between the state, where a call returns to, and the loop of its left-recursive rule."

	^ (loopReturns at: aStateNumber + 1) ifNil: [
			  | state |
			  state := network stateAt: aStateNumber.
			  loopReturns at: aStateNumber + 1 put: ((self loopOf: state ruleIndex)
					   ifNil: [ false ]
					   ifNotNil: [ :loop | self isWayFrom: state toLoop: loop through: loop transitions first target endState ]) ]
]

{ #category : 'accessing' }
AntlrParserAutomaton >> stacks [

	^ stacks
]

{ #category : 'accessing' }
AntlrParserAutomaton >> stacks: anObject [

	stacks := anObject
]

{ #category : 'accessing' }
AntlrParserAutomaton >> tooShort [

	^ tooShort
]
