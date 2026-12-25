"
I write a network as the list of numbers that the ANTLR tool puts into its generated code and into its .interp files. Two networks with the same numbers decide the same, so this is how I am used to check the networks of this project against those of the official tool.

	AntlrNetworkSerializer new serialize: aNetwork
"
Class {
	#name : 'AntlrNetworkSerializer',
	#superclass : 'Object',
	#instVars : [
		'network',
		'numbers',
		'sets'
	],
	#category : 'ANTLR-Conformance-Networks',
	#package : 'ANTLR-Conformance',
	#tag : 'Networks'
}

{ #category : 'private' }
AntlrNetworkSerializer >> addCounted: aCollection [

	numbers
		add: aCollection size;
		addAll: aCollection
]

{ #category : 'private' }
AntlrNetworkSerializer >> addDecisions [

	self addCounted: (self numbersOf: network decisions)
]

{ #category : 'private' }
AntlrNetworkSerializer >> addHeader [

	numbers
		add: 4;
		add: (network isLexer
				 ifTrue: [ 0 ]
				 ifFalse: [ 1 ]);
		add: network maxTokenType
]

{ #category : 'private' }
AntlrNetworkSerializer >> addLexerActions [

	network isLexer ifFalse: [ ^ self ].
	numbers add: network lexerActions size.
	network lexerActions do: [ :each |
			numbers
				add: each typeCode;
				addAll: each values ]
]

{ #category : 'private' }
AntlrNetworkSerializer >> addModes [

	self addCounted: (self numbersOf: network modeStarts)
]

{ #category : 'private' }
AntlrNetworkSerializer >> addRules [

	numbers add: network ruleCount.
	network ruleStarts doWithIndex: [ :each :index |
			numbers add: each number.
			network isLexer ifTrue: [ numbers add: (network ruleTokenTypes at: index) ] ]
]

{ #category : 'private' }
AntlrNetworkSerializer >> addSet: aSet [
	"The end of the input is not in an interval but has a mark of its own."

	| rest |
	rest := aSet copy.
	rest remove: -1.
	numbers
		add: rest intervalCount;
		add: ((aSet includes: -1)
				 ifTrue: [ 1 ]
				 ifFalse: [ 0 ]).
	numbers addAll: rest bounds
]

{ #category : 'private' }
AntlrNetworkSerializer >> addSets [
	"The sets come in the order in which the transitions use them."

	sets := OrderedDictionary new.
	self transitionsDo: [ :state :transition | transition isSetLabel ifTrue: [ sets at: transition set ifAbsentPut: [ sets size ] ] ].
	numbers add: sets size.
	sets keysDo: [ :each | self addSet: each ]
]

{ #category : 'private' }
AntlrNetworkSerializer >> addStates [

	numbers add: network states size.
	network states do: [ :each |
			numbers
				add: each typeCode;
				add: each ruleIndex.
			each isLoopEnd ifTrue: [ numbers add: each loopBackState number ].
			each isBlockStart ifTrue: [ numbers add: each endState number ] ].
	self addCounted: (self numbersOf: (network states select: [ :each | each isDecision and: [ each isNonGreedy ] ])).
	self addCounted: (self numbersOf: (network ruleStarts select: [ :each | each isLeftRecursive ]))
]

{ #category : 'private' }
AntlrNetworkSerializer >> addTransitions [

	| count |
	count := 0.
	self transitionsDo: [ :state :transition | count := count + 1 ].
	numbers add: count.
	self transitionsDo: [ :state :transition |
			numbers
				add: state number;
				add: transition nextState number;
				add: transition typeCode;
				addAll: (transition isSetLabel
						 ifTrue: [
								 {
									 (sets at: transition set).
									 0.
									 0 } ]
						 ifFalse: [ transition values ]) ]
]

{ #category : 'private' }
AntlrNetworkSerializer >> numbersOf: aCollection [

	^ aCollection collect: [ :each | each number ]
]

{ #category : 'serializing' }
AntlrNetworkSerializer >> serialize: aNetwork [

	network := aNetwork.
	numbers := OrderedCollection new.
	self
		addHeader;
		addStates;
		addRules;
		addModes;
		addSets;
		addTransitions;
		addDecisions;
		addLexerActions.
	^ numbers asArray
]

{ #category : 'private' }
AntlrNetworkSerializer >> transitionsDo: aBlock [
	"What follows the end of a rule is not written: it can be told from the calls."

	network states
		reject: [ :each | each isRuleStop ]
		thenDo: [ :state | state transitions do: [ :each | aBlock value: state value: each ] ]
]
