"
I build the network of a parser grammar from its syntax tree.

The states have the same numbers as in the network that the ANTLR tool writes, which is how the tests compare the two.
"
Class {
	#name : 'AntlrNetworkBuilder',
	#superclass : 'AntlrNodeVisitor',
	#instVars : [
		'grammar',
		'log',
		'network',
		'rule',
		'tokenTable',
		'loops',
		'optionals',
		'rulesByName'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'building' }
AntlrNetworkBuilder >> addRuleStates [

	network ruleStarts: (Array new: grammar rules size).
	network ruleStops: (Array new: grammar rules size).
	grammar rules do: [ :each |
			| start stop |
			start := self newState: AntlrRuleStartState.
			stop := self newState: AntlrRuleStopState.
			start
				ruleIndex: each index;
				stopState: stop;
				isLeftRecursive: each isLeftRecursive.
			stop ruleIndex: each index.
			network ruleStarts at: each index + 1 put: start.
			network ruleStops at: each index + 1 put: stop ]
]

{ #category : 'private' }
AntlrNetworkBuilder >> blockOf: aRepeat startingWith: aClass [
	"Answer the start of the block that aRepeat repeats. It is a decision when there is more than one alternative."

	| fragments start |
	fragments := self visitAll: aRepeat block alternatives.
	start := self newState: aClass.
	fragments size > 1 ifTrue: [ network addDecision: start ].
	self join: fragments from: start.
	aRepeat block state: start.
	loops add: start.
	^ start
]

{ #category : 'building' }
AntlrNetworkBuilder >> build [
	"Answer the network."

	self
		prepare;
		addRuleStates.
	grammar rules do: [ :each | self visit: each ].
	self finish.
	^ network
]

{ #category : 'private' }
AntlrNetworkBuilder >> chain: fragments [
	"Put the fragments one behind the other. Where one transition is all of a fragment, it leads straight to the next one."

	fragments overlappingPairsDo: [ :one :next |
			(self isSingleTransition: one)
				ifTrue: [
						one left firstTransition nextState: next left.
						network removeState: one right ]
				ifFalse: [ self epsilonFrom: one right to: next left ] ].
	^ AntlrFragment from: fragments first left to: fragments last right
]

{ #category : 'checking' }
AntlrNetworkBuilder >> checkLoops [
	"A loop around something that can be empty would never end."

	| analyzer |
	analyzer := AntlrLookAnalyzer new
		            network: network;
		            yourself.
	loops do: [ :each |
			| owner look |
			owner := grammar rules at: each ruleIndex + 1.
			look := analyzer lookFrom: each to: each endState.
			look reachesEnd ifTrue: [ self reportEmptyLoopIn: owner ].
			(look tokens includes: -1) ifTrue: [
				log error: 186 at: owner token message: ('a loop in the rule {1} can match the end of the input' format: { owner name }) ] ]
]

{ #category : 'checking' }
AntlrNetworkBuilder >> checkOptionals [

	| analyzer |
	analyzer := AntlrLookAnalyzer new
		            network: network;
		            yourself.
	optionals do: [ :each |
			(self isEmptyBeforeExit: each with: analyzer) ifTrue: [
					| owner |
					owner := grammar rules at: each ruleIndex + 1.
					log
						warning: 154
						at: owner token
						message: ('an optional part of the rule {1} can already match nothing' format: { owner name }) ] ]
]

{ #category : 'private' }
AntlrNetworkBuilder >> decide: aRepeat at: aState between: aBlockStart and: aLoopEnd [
	"The first transition is the preferred one."

	aRepeat isGreedy
		ifTrue: [
				self warnAboutWildcardIn: aRepeat.
				self epsilonFrom: aState to: aBlockStart.
				self epsilonFrom: aState to: aLoopEnd ]
		ifFalse: [
				self epsilonFrom: aState to: aLoopEnd.
				self epsilonFrom: aState to: aBlockStart ]
]

{ #category : 'private' }
AntlrNetworkBuilder >> emptyFragment [

	^ self fragmentWith: [ :end | AntlrEpsilonTransition to: end ]
]

{ #category : 'private' }
AntlrNetworkBuilder >> epsilonFrom: aState to: anotherState [

	aState addTransition: (AntlrEpsilonTransition to: anotherState)
]

{ #category : 'building' }
AntlrNetworkBuilder >> finish [
	"The end of a rule leads to what follows each call to it, or to the end of the input when nothing calls it."

	| end |
	self followCallsDo: [ :call | self epsilonFrom: (network ruleStops at: call ruleIndex + 1) to: call followState ].
	end := self newState: AntlrBasicState.
	network ruleStops do: [ :each | each transitions ifEmpty: [ each addTransition: ((AntlrAtomTransition to: end) label: -1) ] ].
	network renumberStates.
	self
		checkLoops;
		checkOptionals
]

{ #category : 'building' }
AntlrNetworkBuilder >> followCallsDo: aBlock [

	network states do: [ :each |
			(each isNotNil and: [ each isBasic and: [ each transitions size = 1 and: [ each firstTransition isRule ] ] ]) ifTrue: [
				aBlock value: each firstTransition ] ]
]

{ #category : 'private' }
AntlrNetworkBuilder >> fragmentOf: anElement calling: aRuleName precedence: anInteger [

	| called |
	called := rulesByName at: aRuleName.
	^ self fragmentOf: anElement with: [ :end |
			  (AntlrRuleTransition to: (network ruleStarts at: called index + 1))
				  ruleIndex: called index;
				  precedence: anInteger;
				  followState: end;
				  yourself ]
]

{ #category : 'private' }
AntlrNetworkBuilder >> fragmentOf: anElement with: aBlock [

	| fragment |
	fragment := self fragmentWith: aBlock.
	anElement state: fragment left.
	^ fragment
]

{ #category : 'private' }
AntlrNetworkBuilder >> fragmentWith: aBlock [
	"Answer two new states joined by the transition that aBlock makes for the second one."

	| fragment |
	fragment := self newFragment.
	fragment left addTransition: (aBlock value: fragment right).
	^ fragment
]

{ #category : 'accessing' }
AntlrNetworkBuilder >> grammar: aGrammar [

	grammar := aGrammar
]

{ #category : 'initialization' }
AntlrNetworkBuilder >> initialize [

	super initialize.
	network := AntlrNetwork new.
	loops := OrderedCollection new.
	optionals := OrderedCollection new
]

{ #category : 'checking' }
AntlrNetworkBuilder >> isEmptyBeforeExit: aBlockStart with: anAnalyzer [
	"The exit of an optional block goes straight to its end, and does not count."

	^ aBlockStart transitions anySatisfy: [ :each |
		  each target ~~ aBlockStart endState and: [ (anAnalyzer lookFrom: each target to: aBlockStart endState) reachesEnd ] ]
]

{ #category : 'private' }
AntlrNetworkBuilder >> isSingleTransition: aFragment [

	^ aFragment left isBasic and: [
			  aFragment right isBasic and: [
				  aFragment left transitions size = 1 and: [ aFragment left firstTransition nextState == aFragment right ] ] ]
]

{ #category : 'private' }
AntlrNetworkBuilder >> join: fragments from: aStartState [
	"Lead from aStartState into each alternative, and from each alternative to a common end."

	| end |
	end := self newState: AntlrBlockEndState.
	aStartState endState: end.
	end startState: aStartState.
	fragments do: [ :each |
			self epsilonFrom: aStartState to: each left.
			self epsilonFrom: each right to: end.
			self shortenFrom: each left ]
]

{ #category : 'accessing' }
AntlrNetworkBuilder >> log: aLog [

	log := aLog
]

{ #category : 'private' }
AntlrNetworkBuilder >> newFragment [
	"Answer two new states that no transition joins yet."

	| left |
	left := self newState: AntlrBasicState.
	^ AntlrFragment from: left to: (self newState: AntlrBasicState)
]

{ #category : 'private' }
AntlrNetworkBuilder >> newState: aClass [

	^ network addState: (aClass new
			   ruleIndex: (rule ifNil: [ -1 ] ifNotNil: [ rule index ]);
			   yourself)
]

{ #category : 'building' }
AntlrNetworkBuilder >> prepare [

	rulesByName := Dictionary new.
	grammar rules do: [ :each | rulesByName at: each name put: each ].
	network maxTokenType: tokenTable maxType
]

{ #category : 'checking' }
AntlrNetworkBuilder >> reportEmptyLoopIn: aRule [

	aRule isLeftRecursive
		ifTrue: [
				log
					error: 148
					at: aRule token
					message: ('a left-recursive alternative of the rule {1} can be followed by nothing' format: { aRule name }) ]
		ifFalse: [
			log
				error: 153
				at: aRule token
				message: ('a loop in the rule {1} can match nothing, so it would not end' format: { aRule name }) ]
]

{ #category : 'private' }
AntlrNetworkBuilder >> shorten: aState [

	| transition next |
	(aState isBasic and: [ aState transitions size = 1 ]) ifFalse: [ ^ self ].
	transition := aState firstTransition.
	next := transition nextState.
	(next isBasic and: [ next transitions size = 1 and: [ next firstTransition isPlainEpsilon ] ]) ifFalse: [ ^ self ].
	(next firstTransition target isBlockEnd or: [ next firstTransition target isLoopBack ]) ifFalse: [ ^ self ].
	transition nextState: next firstTransition target.
	network removeState: next
]

{ #category : 'private' }
AntlrNetworkBuilder >> shortenFrom: aState [
	"Remove the states that only lead to the end of the block. A state behind a call to a rule stays: ANTLR does not look there either."

	| visited waiting |
	visited := IdentitySet new.
	waiting := OrderedCollection with: aState.
	[ waiting isEmpty ] whileFalse: [
			| state |
			state := waiting removeLast.
			(visited includes: state) ifFalse: [
					visited add: state.
					self shorten: state.
					state transitions do: [ :each | each isRule ifFalse: [ waiting addLast: each target ] ] ] ]
]

{ #category : 'accessing' }
AntlrNetworkBuilder >> tokenTable: aTokenTable [

	tokenTable := aTokenTable
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitAction: anAction [

	^ self fragmentOf: anAction with: [ :end |
			  (AntlrActionTransition to: end)
				  ruleIndex: rule index;
				  actionIndex: -1;
				  yourself ]
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitAll: aCollection [

	^ aCollection collect: [ :each | self visit: each ]
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitAlternative: anAlternative [

	anAlternative elements ifEmpty: [ ^ self emptyFragment ].
	^ self chain: (self visitAll: anAlternative elements)
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitBlock: aBlock [

	| fragments start |
	fragments := self visitAll: aBlock alternatives.
	fragments size = 1 ifTrue: [
			aBlock state: fragments first left.
			^ fragments first ].
	start := self newState: AntlrBasicBlockStartState.
	network addDecision: start.
	self join: fragments from: start.
	aBlock state: start.
	^ AntlrFragment from: start to: start endState
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitCharacterRange: aRange [

	log error: 181 at: aRange token message: 'a parser rule cannot have a range'.
	^ self visit: aRange from
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitLabel: aLabel [

	^ self visit: aLabel element
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitLiteral: aLiteral [

	^ self fragmentOf: aLiteral with: [ :end | (AntlrAtomTransition to: end) label: (tokenTable typeOf: aLiteral text) ]
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitOptional: anOptional [

	| fragments start |
	fragments := self visitAll: anOptional block alternatives.
	start := self newState: AntlrBasicBlockStartState.
	network addDecision: start.
	self join: fragments from: start.
	optionals add: start.
	start isNonGreedy: anOptional isGreedy not.
	start addTransition: (AntlrEpsilonTransition to: start endState) at: (anOptional isGreedy
			 ifTrue: [ start transitions size + 1 ]
			 ifFalse: [ 1 ]).
	anOptional block state: start.
	anOptional state: start.
	^ AntlrFragment from: start to: start endState
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitPlus: aPlus [

	| start loop end |
	start := self blockOf: aPlus startingWith: AntlrPlusBlockStartState.
	loop := self newState: AntlrPlusLoopBackState.
	loop isNonGreedy: aPlus isGreedy not.
	network addDecision: loop.
	end := self newState: AntlrLoopEndState.
	start loopBackState: loop.
	end loopBackState: loop.
	aPlus state: loop.
	self epsilonFrom: start endState to: loop.
	self
		decide: aPlus
		at: loop
		between: start
		and: end.
	^ AntlrFragment from: start to: end
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitPrecedence: aPrecedence [

	^ self fragmentOf: aPrecedence with: [ :end | (AntlrPrecedenceTransition to: end) precedence: aPrecedence precedence ]
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitPredicate: aPredicate [

	^ self fragmentOf: aPredicate with: [ :end |
			  (AntlrPredicateTransition to: end)
				  ruleIndex: rule index;
				  predicateIndex: aPredicate index;
				  isContextDependent: aPredicate isContextDependent;
				  yourself ]
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitRule: aRule [

	| fragment |
	rule := aRule.
	fragment := self visit: aRule block.
	self epsilonFrom: (network ruleStarts at: aRule index + 1) to: fragment left.
	self epsilonFrom: fragment right to: (network ruleStops at: aRule index + 1)
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitRuleCall: aCall [

	^ self fragmentOf: aCall calling: aCall name precedence: (aCall precedence ifNil: [ 0 ])
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitSet: aSet [

	| set |
	set := AntlrIntervalSet new.
	aSet elements do: [ :each | set add: (tokenTable typeOf: each token text) ].
	^ self fragmentOf: aSet with: [ :end |
			  ((aSet isInverted
				    ifTrue: [ AntlrNotSetTransition ]
				    ifFalse: [ AntlrSetTransition ]) to: end) set: set ]
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitStar: aStar [

	| start entry end loop |
	start := self blockOf: aStar startingWith: AntlrStarBlockStartState.
	entry := self newState: AntlrStarLoopEntryState.
	entry isNonGreedy: aStar isGreedy not.
	network addDecision: entry.
	end := self newState: AntlrLoopEndState.
	loop := self newState: AntlrStarLoopBackState.
	entry loopBackState: loop.
	end loopBackState: loop.
	aStar state: entry.
	self
		decide: aStar
		at: entry
		between: start
		and: end.
	self epsilonFrom: start endState to: loop.
	self epsilonFrom: loop to: entry.
	^ AntlrFragment from: entry to: end
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitToken: aToken [

	^ self fragmentOf: aToken with: [ :end | (AntlrAtomTransition to: end) label: (tokenTable typeOf: aToken name) ]
]

{ #category : 'visiting' }
AntlrNetworkBuilder >> visitWildcard: aWildcard [

	^ self fragmentOf: aWildcard with: [ :end | AntlrWildcardTransition to: end ]
]

{ #category : 'checking' }
AntlrNetworkBuilder >> warnAboutWildcardIn: aRepeat [

	aRepeat block hasWildcardAlternative ifTrue: [
			log
				warning: 131
				at: aRepeat token
				message:
				('this loop takes everything up to the end of the input: {1}? stops as early as it can' format: { aRepeat token text }) ]
]
