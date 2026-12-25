"
I read a text by the rules of a grammar, and make a tree of it. I read the whole text even when it has errors.

	parser := grammar parserOn: '1 + + 2'.
	tree := parser parse.
	parser errors

The blocks that stand for the code of a parser grammar get me as their first argument.

Internal representation
	automaton: what is the same for every text
	rules: the rules, in the order of the grammar
	vocabulary: the names of the tokens
	tokens: the token stream
	context: the node of the rule I am in
	state: the number of the network state I am in
	precedences: the precedences of the left-recursive rules around this one
	precedence: the one of the left-recursive rule I am in, or -1
	predictor: chooses the alternatives
	recovery: knows what to do with an error
	errors: the errors of the text, those of the lexer included
	listeners: are told about the nodes while I make them
	isBuildingTree: whether the nodes get children
	hasMatchedEnd: whether the end of the source was matched
	isReportingDecisions: whether ambiguities go to the errors
"
Class {
	#name : 'AntlrParser',
	#superclass : 'Object',
	#instVars : [
		'automaton',
		'rules',
		'vocabulary',
		'tokens',
		'context',
		'state',
		'precedences',
		'precedence',
		'predictor',
		'recovery',
		'errors',
		'listeners',
		'isBuildingTree',
		'hasMatchedEnd',
		'isReportingDecisions'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'running' }
AntlrParser >> addError: aToken [

	self addLeaf: (AntlrErrorTree new
			 token: aToken;
			 yourself)
]

{ #category : 'running' }
AntlrParser >> addLeaf: aTokenTree [

	isBuildingTree
		ifTrue: [ context addChild: aTokenTree ]
		ifFalse: [ aTokenTree parent: context ].
	listeners do: [ :each | aTokenTree tellListener: each ]
]

{ #category : 'initialization' }
AntlrParser >> addListener: aListener [
	"aListener hears of each node while I make it. At that time, the node has no children yet."

	listeners := listeners copyWith: aListener
]

{ #category : 'testing' }
AntlrParser >> allowsPrecedence: anInteger [
	"Answer whether an operator of this precedence can be read here."

	^ anInteger >= precedence
]

{ #category : 'accessing' }
AntlrParser >> automaton [

	^ automaton
]

{ #category : 'initialization' }
AntlrParser >> automaton: anAutomaton [

	automaton := anAutomaton.
	predictor automaton: anAutomaton
]

{ #category : 'running' }
AntlrParser >> beginOperatorsOf: aNode precedence: aPrecedence [
	"Enter a left-recursive rule. Its node becomes a child only when it is complete, because an operator can put another node above it."

	precedences addLast: precedence.
	precedence := aPrecedence.
	context := aNode.
	aNode start: tokens next.
	self tellEnter
]

{ #category : 'running' }
AntlrParser >> consume [
	"Go behind the next token and put it into the tree."

	| token |
	token := tokens next.
	token isEnd ifFalse: [ tokens advance ].
	(isBuildingTree or: [ listeners isNotEmpty ]) ifFalse: [ ^ self ].
	recovery isRecovering
		ifTrue: [ self addError: token ]
		ifFalse: [
				self addLeaf: (AntlrTokenTree new
						 token: token;
						 yourself) ]
]

{ #category : 'accessing' }
AntlrParser >> context [

	^ context
]

{ #category : 'reporting' }
AntlrParser >> decision: aState isAmbiguous: alternatives from: start to: stop seenAt: aPlace isExact: aBoolean [
	"alternatives has a bit for each alternative that is possible. When the ambiguity is not exact, this is not certain, so it is not reported."

	| numbers |
	aBoolean ifFalse: [ ^ self ].
	numbers := (1 to: alternatives highBit) select: [ :each | (alternatives bitAt: each) = 1 ].
	self
		report: 'reportAmbiguity d={1}: ambigAlts={3}, input={2}'
		for: aState
		from: start
		to: stop
		seenAt: aPlace
		with: (String streamContents: [ :stream |
					 stream << '{'.
					 numbers do: [ :each | stream print: each ] separatedBy: [ stream << ', ' ].
					 stream << '}' ])
]

{ #category : 'reporting' }
AntlrParser >> decision: aState neededContextFrom: start to: stop [

	self
		report: 'reportContextSensitivity d={1}, input={2}'
		for: aState
		from: start
		to: stop
		seenAt: stop
]

{ #category : 'reporting' }
AntlrParser >> decision: aState needsFullContextFrom: start to: stop [

	self
		report: 'reportAttemptingFullContext d={1}, input={2}'
		for: aState
		from: start
		to: stop
		seenAt: stop
]

{ #category : 'running' }
AntlrParser >> endOperatorsIn: aCaller [
	"Leave a left-recursive rule and answer its last node."

	| node |
	precedence := precedences removeLast.
	node := context.
	node stop: tokens previous.
	[ context == aCaller ] whileFalse: [
			self tellExit.
			context := context parent ].
	(isBuildingTree and: [ aCaller isNotNil ]) ifTrue: [ aCaller addChild: node ].
	^ node
]

{ #category : 'running' }
AntlrParser >> enterRule: aNode [

	context := aNode.
	aNode start: tokens next.
	isBuildingTree ifTrue: [ aNode parent ifNotNil: [ :parent | parent addChild: aNode ] ].
	self tellEnter
]

{ #category : 'accessing' }
AntlrParser >> errors [

	^ errors
]

{ #category : 'accessing' }
AntlrParser >> errors: anObject [

	errors := anObject
]

{ #category : 'running' }
AntlrParser >> exitRule [

	context stop: (hasMatchedEnd
			 ifTrue: [ tokens next ]
			 ifFalse: [ tokens previous ]).
	self tellExit.
	state := context invokingState.
	context := context parent
]

{ #category : 'accessing' }
AntlrParser >> expected [
	"Answer the types of the tokens that can come next."

	^ self expectedAt: state in: context
]

{ #category : 'accessing' }
AntlrParser >> expectedAt: aStateNumber in: aNode [
	"When the rule can end here, what comes after its call counts too, and so on. When all rules can end, so can the source."

	| look result |
	look := automaton lookAt: (automaton network stateAt: aStateNumber).
	look reachesEnd ifFalse: [ ^ look tokens ].
	result := AntlrIntervalSet new.
	result addAll: look tokens.
	aNode callersDo: [ :caller |
			look := automaton lookAfterCallAt: caller.
			result addAll: look tokens.
			look reachesEnd ifFalse: [ ^ result ] ].
	result add: -1.
	^ result
]

{ #category : 'accessing' }
AntlrParser >> hasMatchedEnd [

	^ hasMatchedEnd
]

{ #category : 'initialization' }
AntlrParser >> initialize [

	super initialize.
	state := -1.
	precedence := -1.
	precedences := OrderedCollection new.
	errors := OrderedCollection new.
	listeners := #(  ).
	isBuildingTree := true.
	hasMatchedEnd := false.
	isReportingDecisions := false.
	predictor := AntlrPredictor new
		             parser: self;
		             yourself.
	self recovery: AntlrErrorRecovery new
]

{ #category : 'accessing' }
AntlrParser >> isBuildingTree [

	^ isBuildingTree
]

{ #category : 'accessing' }
AntlrParser >> isBuildingTree: anObject [

	isBuildingTree := anObject
]

{ #category : 'accessing' }
AntlrParser >> isReportingDecisions [

	^ isReportingDecisions
]

{ #category : 'accessing' }
AntlrParser >> lexer [

	^ tokens lexer
]

{ #category : 'initialization' }
AntlrParser >> lexer: aLexer [
	"The errors of the lexer and mine come in one list, in the order they were found."

	aLexer errors: errors.
	tokens := AntlrTokenStream new
		          lexer: aLexer;
		          yourself
]

{ #category : 'accessing' }
AntlrParser >> listeners [

	^ listeners
]

{ #category : 'running' }
AntlrParser >> match: aTokenType [
	"Read a token and answer it."

	| token |
	token := tokens next.
	token type = aTokenType ifFalse: [ ^ self matchAfterRecovery ].
	aTokenType = -1 ifTrue: [ hasMatchedEnd := true ].
	recovery matched.
	self consume.
	^ token
]

{ #category : 'running' }
AntlrParser >> matchAfterRecovery [

	| token |
	token := recovery recoverInline.
	(isBuildingTree and: [ token index = 0 ]) ifTrue: [
			context addChild: (AntlrErrorTree new
					 token: token;
					 yourself) ].
	^ token
]

{ #category : 'running' }
AntlrParser >> matchAny [

	| token |
	token := tokens next.
	token type > 0 ifFalse: [ ^ self matchAfterRecovery ].
	recovery matched.
	self consume.
	^ token
]

{ #category : 'running' }
AntlrParser >> matchAnyOf: aTransition [

	| token |
	token := tokens next.
	(aTransition matches: token type upTo: automaton maxTokenType) ifFalse: [ ^ recovery recoverInline ].
	token isEnd ifTrue: [ hasMatchedEnd := true ].
	recovery matched.
	self consume.
	^ token
]

{ #category : 'accessing' }
AntlrParser >> node [
	"Answer the node of the rule I am in."

	^ context
]

{ #category : 'parsing' }
AntlrParser >> parse [
	"Parse with the first rule of the grammar."

	^ rules first runOn: self precedence: 0 with: nil
]

{ #category : 'parsing' }
AntlrParser >> parse: aRuleName [
	"Answer the tree of the rule. It begins at the next token, and it does not need to reach the end of the source."

	^ (self ruleNamed: aRuleName) runOn: self precedence: 0 with: nil
]

{ #category : 'accessing' }
AntlrParser >> precedence [

	^ precedence
]

{ #category : 'accessing' }
AntlrParser >> precedence: anObject [

	precedence := anObject
]

{ #category : 'accessing' }
AntlrParser >> precedences [

	^ precedences
]

{ #category : 'running' }
AntlrParser >> predict: aDecisionNumber [

	^ predictor predict: aDecisionNumber
]

{ #category : 'accessing' }
AntlrParser >> predictionMode: aSymbol [
	"aSymbol is #ll, which is always right, #sll, which is faster but can find an error where there is none, or #exactLL, which reads on until an ambiguity is certain."

	predictor mode: aSymbol
]

{ #category : 'accessing' }
AntlrParser >> predictor [

	^ predictor
]

{ #category : 'accessing' }
AntlrParser >> predictor: anObject [

	predictor := anObject
]

{ #category : 'reporting' }
AntlrParser >> printToken: aToken on: aStream [

	aStream << '''' << (AntlrToken visibleFormOf: aToken text) << ''''
]

{ #category : 'running' }
AntlrParser >> pushOperatorOf: aStateNumber leftLabel: aLabel isList: aBoolean [
	"An operator comes after the node I am at. Make a new node, with this one as its left operand."

	| left |
	left := context.
	context := AntlrRuleTree new
		           rule: left rule;
		           parent: left parent;
		           invokingState: left invokingState;
		           start: left start;
		           yourself.
	left
		parent: context;
		invokingState: aStateNumber;
		stop: tokens previous.
	aLabel ifNotNil: [
			aBoolean
				ifTrue: [ context at: aLabel add: left ]
				ifFalse: [ context at: aLabel put: left ] ].
	isBuildingTree ifTrue: [ context addChild: left ].
	self tellEnter
]

{ #category : 'accessing' }
AntlrParser >> recovery [

	^ recovery
]

{ #category : 'initialization' }
AntlrParser >> recovery: anErrorRecovery [

	recovery := anErrorRecovery.
	anErrorRecovery parser: self
]

{ #category : 'reporting' }
AntlrParser >> report: aFormat for: aState from: start to: stop seenAt: aPlace [

	self
		report: aFormat
		for: aState
		from: start
		to: stop
		seenAt: aPlace
		with: nil
]

{ #category : 'reporting' }
AntlrParser >> report: aFormat for: aState from: start to: stop seenAt: aPlace with: anObject [
	"Report a decision in the words of ANTLR."

	isReportingDecisions ifFalse: [ ^ self ].
	self
		reportError: (aFormat format: {
					 ('{1} ({2})' format: {
							  aState decision.
							  (rules at: aState ruleIndex + 1) name }).
					 ('''{1}''' format: { (tokens textFrom: (tokens visibleAt: start) to: (tokens visibleAt: stop)) }).
					 anObject })
		at: (tokens visibleAt: aPlace)
]

{ #category : 'accessing' }
AntlrParser >> reportDecisions [
	"Tell with the errors when a decision needs the full context, and when the text is ambiguous there. This is of use to improve a grammar."

	isReportingDecisions := true
]

{ #category : 'reporting' }
AntlrParser >> reportError: aString at: aToken [

	errors addLast: (AntlrSyntaxError new
			 line: aToken line;
			 column: aToken column;
			 messageText: aString;
			 offender: aToken;
			 recognizer: self;
			 yourself)
]

{ #category : 'accessing' }
AntlrParser >> ruleNamed: aRuleName [

	^ rules
		  detect: [ :each | each name = aRuleName ]
		  ifNone: [ AntlrRunError signal: ('the grammar has no rule {1}' format: { aRuleName }) ]
]

{ #category : 'accessing' }
AntlrParser >> ruleNames [
	"Answer the names of the rules that are open, the last one first."

	| names node |
	names := OrderedCollection new.
	node := context.
	[ node isNil ] whileFalse: [
			names addLast: node ruleName.
			node := node parent ].
	^ names asArray
]

{ #category : 'accessing' }
AntlrParser >> rules [

	^ rules
]

{ #category : 'accessing' }
AntlrParser >> rules: anObject [

	rules := anObject
]

{ #category : 'accessing' }
AntlrParser >> state [

	^ state
]

{ #category : 'accessing' }
AntlrParser >> state: anObject [

	state := anObject
]

{ #category : 'running' }
AntlrParser >> synchronize [

	recovery synchronize
]

{ #category : 'listening' }
AntlrParser >> tellEnter [

	listeners do: [ :each | each enterRule: context ]
]

{ #category : 'listening' }
AntlrParser >> tellExit [

	listeners do: [ :each | each exitRule: context ]
]

{ #category : 'testing' }
AntlrParser >> testPredicate: anIndex in: aNode [

	^ (automaton predicates at: anIndex) cull: self cull: aNode
]

{ #category : 'accessing' }
AntlrParser >> tokens [

	^ tokens
]

{ #category : 'accessing' }
AntlrParser >> vocabulary [

	^ vocabulary
]

{ #category : 'accessing' }
AntlrParser >> vocabulary: anObject [

	vocabulary := anObject
]
