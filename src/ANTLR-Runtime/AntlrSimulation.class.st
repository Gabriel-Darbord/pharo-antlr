"
I go through the network for a prediction. From the places where it can be, I find where it can be after one more token.

I go through a rule that is called, and back to where the call was. Without the full context, I do not know who called the rule of the decision, so I go on after every call to it.

Internal representation
	automaton: the parser automaton, with the network
	predictor: answers the predicates in full context
	stacks: merges the stacks
	isFull: whether I know the rules around the decision
	filterRule: the index of the left-recursive rule when the decision is its loop, else nil
	target: the configurations I am finding
	scopes, scopeKey, visited: where I have been already, for each alternative
	isAtEnd: whether the token is the end of the source, which can be read any number of times
"
Class {
	#name : 'AntlrSimulation',
	#superclass : 'Object',
	#instVars : [
		'automaton',
		'predictor',
		'stacks',
		'isFull',
		'filterRule',
		'target',
		'isAtEnd',
		'hasAskedPredicate',
		'isPathTooShort',
		'entries',
		'pending',
		'agenda'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'closing' }
AntlrSimulation >> addPending: anEntry [
	"The rules that call others come before the ones they call, so that all the calls are known when a rule is entered."

	pending addLast: anEntry.
	agenda add: ((automaton rankAt: anEntry configuration state ruleIndex) bitShift: 32) + pending size
]

{ #category : 'computing' }
AntlrSimulation >> after: aConfigurationSet over: aTokenType [
	"Answer the configurations after one more token, or nil when it cannot come here."

	| stopped moved |
	self begin.
	isAtEnd := aTokenType = -1.
	moved := self moved: aConfigurationSet over: aTokenType.
	stopped := (isFull or: [ isAtEnd ])
		           ifTrue: [ aConfigurationSet configurations select: [ :each | each state isRuleStop ] ]
		           ifFalse: [ #(  ) ].
	(self isDecidedBy: moved besides: stopped)
		ifTrue: [ target := moved ]
		ifFalse: [
				moved do: [ :each | self close: each depth: self blindDepth ].
				self closePending ].
	isAtEnd ifTrue: [ target := self endedAmong: target isClosed: target ~~ moved ].
	(isFull not or: [ target hasRuleStop not ]) ifTrue: [ stopped do: [ :each | target add: each ] ].
	^ target isEmpty
		  ifTrue: [ nil ]
		  ifFalse: [ target ]
]

{ #category : 'closing' }
AntlrSimulation >> arriveAt: aConfiguration depth: anInteger [
	"A token is needed to go on from here. Only the end of the source can be read again and again."

	target add: aConfiguration.
	isAtEnd ifTrue: [ aConfiguration state transitions do: [ :each | each follow: aConfiguration in: self depth: anInteger ] ]
]

{ #category : 'testing' }
AntlrSimulation >> asksPredicatesAt: aDepth [

	^ aDepth > self blindDepth
]

{ #category : 'accessing' }
AntlrSimulation >> automaton [

	^ automaton
]

{ #category : 'accessing' }
AntlrSimulation >> automaton: anObject [

	automaton := anObject
]

{ #category : 'initialization' }
AntlrSimulation >> beFull [
	"Work with the rules around the decision. Here an empty stack is the end of the source, and not any place."

	isFull := true.
	stacks := automaton fullStacks
]

{ #category : 'computing' }
AntlrSimulation >> begin [

	hasAskedPredicate := false.
	isPathTooShort := false.
	isAtEnd := false.
	target := self newSet.
	entries := AntlrNumberMap new.
	pending := OrderedCollection new.
	agenda removeAll
]

{ #category : 'accessing' }
AntlrSimulation >> blindDepth [
	"Answer a depth that says: predicates are not asked any more."

	^ -2
]

{ #category : 'closing' }
AntlrSimulation >> close: aConfiguration depth: anInteger [
	"Go on from here later, when all the ways to come here are known. anInteger is the number of rules that were called since the rule of the decision. It is -1 behind that rule, however far."

	| key entry |
	key := aConfiguration keyAt: anInteger.
	entry := entries at: key ifAbsent: [
			         ^ self addPending: (entries at: key put: (AntlrClosureEntry new
						             configuration: aConfiguration depth: anInteger;
						             yourself)) ].
	(entry configuration merge: aConfiguration with: stacks) ifFalse: [ ^ self ].
	entry isPending ifTrue: [ ^ self ].
	entry isPending: true.
	self addPending: entry
]

{ #category : 'closing' }
AntlrSimulation >> closePending [
	"Find everything that can be reached without a token."

	[ isPathTooShort or: [ agenda isEmpty ] ] whileFalse: [
			| entry |
			entry := pending at: (agenda removeFirst bitAnd: 16rFFFFFFFF).
			entry isPending: false.
			(automaton closureAt: entry configuration state) do: [ :each | each follow: entry configuration in: self depth: entry depth ] ]
]

{ #category : 'testing' }
AntlrSimulation >> comesBackToLoop: aConfiguration [
	"Answer whether this is the loop of a left-recursive rule that was called by its own operators. Then the operators need not be tried here, because the loop that made the call tries them."

	| state stack blockEnd |
	state := aConfiguration state.
	stack := aConfiguration stack.
	stack hasRoot ifTrue: [ ^ false ].
	blockEnd := state transitions first target endState.
	stack returnStates do: [ :each |
			each = AntlrStack unknownReturnState ifTrue: [
					isPathTooShort := true.
					^ false ].
			(self isWayFrom: (automaton network stateAt: each) toLoop: state through: blockEnd) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'closing' }
AntlrSimulation >> depthOutside: anInteger [
	"Behind the rule of the decision it does not matter how far."

	^ anInteger > 0
		  ifTrue: [ anInteger - 1 ]
		  ifFalse: [ anInteger min: -1 ]
]

{ #category : 'private' }
AntlrSimulation >> endedAmong: aConfigurationSet isClosed: aBoolean [
	"The source is at its end, so only the configurations at the end of a rule are left. When I have not looked further yet, those that can go to the end of their rule count too."

	| result |
	aConfigurationSet isAtRuleStops ifTrue: [ ^ aConfigurationSet ].
	result := self newSet.
	aConfigurationSet do: [ :each |
			each state isRuleStop
				ifTrue: [ result add: each ]
				ifFalse: [
						(aBoolean not and: [ each state epsilonOnly and: [ (automaton lookAt: each state) reachesEnd ] ]) ifTrue: [
							result add: (each at: (automaton network ruleStops at: each state ruleIndex + 1)) ] ] ].
	^ result
]

{ #category : 'accessing' }
AntlrSimulation >> filterRule [

	^ filterRule
]

{ #category : 'closing' }
AntlrSimulation >> followLoop: aConfiguration depth: anInteger [
	"The first way from the loop of a left-recursive rule is one more operator."

	| transitions |
	transitions := aConfiguration state transitions.
	((self comesBackToLoop: aConfiguration)
		 ifTrue: [ 2 ]
		 ifFalse: [ 1 ]) to: transitions size do: [ :index | (transitions at: index) follow: aConfiguration in: self depth: anInteger ]
]

{ #category : 'testing' }
AntlrSimulation >> hasAskedPredicate [
	"Answer whether my last answer is true only at this moment, because a predicate of the grammar was asked for it."

	^ hasAskedPredicate
]

{ #category : 'initialization' }
AntlrSimulation >> initialize [

	super initialize.
	isFull := false.
	agenda := AntlrAgenda new.
	self begin
]

{ #category : 'accessing' }
AntlrSimulation >> isAtEnd [

	^ isAtEnd
]

{ #category : 'testing' }
AntlrSimulation >> isDecidedBy: aConfigurationSet besides: stopped [
	"Answer whether it is no use to look further, because only one alternative is left."

	isAtEnd ifTrue: [ ^ false ].
	(stopped isNotEmpty or: [ aConfigurationSet isEmpty ]) ifTrue: [ ^ false ].
	^ aConfigurationSet uniqueAlternative isNotNil
]

{ #category : 'accessing' }
AntlrSimulation >> isFull [

	^ isFull
]

{ #category : 'testing' }
AntlrSimulation >> isPathTooShort [
	"Answer whether my last answer is of no use, because it takes more of the rules around the decision."

	^ isPathTooShort
]

{ #category : 'testing' }
AntlrSimulation >> isWayFrom: aState toLoop: aLoopState through: aBlockEnd [
	"Answer whether nothing but the end of the operator is between the state and the loop."

	| next |
	aState ruleIndex = aLoopState ruleIndex ifFalse: [ ^ false ].
	(aState transitions size = 1 and: [ aState transitions first isEpsilon ]) ifFalse: [ ^ false ].
	aState == aBlockEnd ifTrue: [ ^ true ].
	next := aState transitions first target.
	(aState isBlockEnd and: [ next == aLoopState ]) ifTrue: [ ^ true ].
	next == aBlockEnd ifTrue: [ ^ true ].
	^ next isBlockEnd and: [
		  next transitions size = 1 and: [ next transitions first isEpsilon and: [ next transitions first target == aLoopState ] ] ]
]

{ #category : 'closing' }
AntlrSimulation >> leaveOutermostRule: aConfiguration depth: anInteger [
	"In full context this is the end of the source. Else any call to the rule can be the one. A rule without calls is the last one too."

	(isFull or: [ aConfiguration state transitions isEmpty ]) ifTrue: [
			target add: aConfiguration.
			^ self ].
	aConfiguration state transitions do: [ :each |
			self
				close: (aConfiguration
						 leaveRuleTo: each target
						 isFilterExempt: (filterRule isNotNil and: [ each outermostPrecedenceReturn = filterRule ]))
				depth: (self depthOutside: anInteger) ]
]

{ #category : 'closing' }
AntlrSimulation >> leaveRule: aConfiguration depth: anInteger [
	"Go on after the calls on the stack."

	| stack |
	stack := aConfiguration stack.
	stack hasUnknown ifTrue: [ ^ isPathTooShort := true ].
	stack isRoot ifTrue: [ ^ self leaveOutermostRule: aConfiguration depth: anInteger ].
	1 to: stack size do: [ :index |
			(stack parentAt: index)
				ifNil: [ target add: (aConfiguration at: aConfiguration state stack: stacks root) ]
				ifNotNil: [ :parent |
						self
							close: (aConfiguration at: (automaton network stateAt: (stack returnStateAt: index)) stack: parent)
							depth: (self depthOutside: anInteger) ] ]
]

{ #category : 'computing' }
AntlrSimulation >> moved: aConfigurationSet over: aTokenType [

	| moved |
	moved := self newSet.
	aConfigurationSet do: [ :each |
			each state isRuleStop ifFalse: [
					each state transitions do: [ :transition |
						(transition matches: aTokenType upTo: automaton maxTokenType) ifTrue: [ moved add: (each at: transition target) ] ] ] ].
	^ moved
]

{ #category : 'private' }
AntlrSimulation >> newSet [

	^ AntlrConfigurationSet new
		  stacks: stacks;
		  yourself
]

{ #category : 'accessing' }
AntlrSimulation >> predictor [

	^ predictor
]

{ #category : 'accessing' }
AntlrSimulation >> predictor: anObject [

	predictor := anObject
]

{ #category : 'computing' }
AntlrSimulation >> require: aCondition for: aConfiguration depth: anInteger [
	"In full context the condition can be asked right now. Else it is collected."

	isFull ifFalse: [
			^ self
				  close:
				  (aConfiguration
					   at: aConfiguration state
					   condition: (automaton knownConditionLike: (aConfiguration condition and: aCondition)))
				  depth: anInteger ].
	aCondition isPrecedence ifFalse: [ hasAskedPredicate := true ].
	(predictor holds: aCondition) ifTrue: [ self close: aConfiguration depth: anInteger ]
]

{ #category : 'accessing' }
AntlrSimulation >> stacks [

	^ stacks
]

{ #category : 'accessing' }
AntlrSimulation >> stacks: anObject [

	stacks := anObject
]

{ #category : 'computing' }
AntlrSimulation >> startOf: aDecisionCache on: aStack [
	"Answer the configurations before the first token."

	self begin.
	filterRule := aDecisionCache isPrecedenceDecision ifTrue: [ aDecisionCache state ruleIndex ].
	aDecisionCache state transitions doWithIndex: [ :each :index |
			self
				close: (AntlrConfiguration new
						 state: each target
						 alternative: index
						 stack: aStack
						 condition: automaton noCondition)
				depth: 0 ].
	self closePending.
	^ target
]

{ #category : 'accessing' }
AntlrSimulation >> target [

	^ target
]

{ #category : 'accessing' }
AntlrSimulation >> target: anObject [

	target := anObject
]
