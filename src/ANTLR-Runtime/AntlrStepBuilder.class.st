"
I make the steps of the rules of a grammar.

Internal representation
	compiled: the grammar
	code: found the blocks for the code in the grammar
	rules: the parser rules by name
	rule: the parser rule I am at
	network: the network of the grammar
"
Class {
	#name : 'AntlrStepBuilder',
	#superclass : 'AntlrNodeVisitor',
	#instVars : [
		'compiled',
		'code',
		'rules',
		'rule',
		'network'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'building' }
AntlrStepBuilder >> alternativesOf: aBlock [

	^ aBlock alternatives collect: [ :each | self visit: each ] as: Array
]

{ #category : 'building' }
AntlrStepBuilder >> argumentNamesIn: aString [
	"The code is in the language of a target: a type and a name, or a name, a colon and a type. A default value can follow."

	aString ifNil: [ ^ #(  ) ].
	^ (self declarationsIn: aString) collect: [ :each |
			  | declaration colon |
			  declaration := each copyUpTo: $=.
			  colon := declaration indexOf: $:.
			  colon > 0
				  ifTrue: [ (declaration first: colon - 1) trimBoth ]
				  ifFalse: [ self lastNameIn: declaration trimBoth ] ]
]

{ #category : 'building' }
AntlrStepBuilder >> build [
	"Answer the parser rules in the order of the grammar. They exist before their steps, because rules call each other."

	rules := Dictionary new.
	compiled rules do: [ :each |
			rules at: each name put: (AntlrParserRule new
					 name: each name;
					 index: each index;
					 startState: (network ruleStarts at: each index + 1) number;
					 isLeftRecursive: each isLeftRecursive;
					 vocabulary: compiled vocabulary;
					 argumentNames: (self argumentNamesIn: each arguments);
					 yourself) ].
	^ compiled rules collect: [ :each | self visit: each ] as: Array
]

{ #category : 'building' }
AntlrStepBuilder >> choiceOf: steps at: aBlock [
	"There is nothing to choose when there is one alternative."

	| looks |
	steps size = 1 ifTrue: [ ^ steps first ].
	looks := self looksOf: aBlock state.
	^ (looks ifNil: [ AntlrChoiceStep new ] ifNotNil: [
				   AntlrTokenChoiceStep new
					   looks: looks;
					   yourself ])
		  state: aBlock state number;
		  decision: aBlock state decision;
		  steps: steps asArray;
		  yourself
]

{ #category : 'accessing' }
AntlrStepBuilder >> code [

	^ code
]

{ #category : 'accessing' }
AntlrStepBuilder >> code: anObject [

	code := anObject
]

{ #category : 'accessing' }
AntlrStepBuilder >> compiled [

	^ compiled
]

{ #category : 'initialization' }
AntlrStepBuilder >> compiled: aCompiledParser [

	compiled := aCompiledParser.
	network := aCompiledParser network
]

{ #category : 'building' }
AntlrStepBuilder >> declarationsIn: aString [
	"Cut the text at its commas, except those inside brackets, such as in Map<String, Integer> m."

	| result depth start |
	result := OrderedCollection new.
	depth := 0.
	start := 1.
	aString withIndexDo: [ :each :index |
			('<([{' includes: each) ifTrue: [ depth := depth + 1 ].
			('>)]}' includes: each) ifTrue: [ depth := depth - 1 ].
			(each = $, and: [ depth = 0 ]) ifTrue: [
					result add: (aString copyFrom: start to: index - 1).
					start := index + 1 ] ].
	result add: (aString allButFirst: start - 1).
	^ result reject: [ :each | each trimBoth isEmpty ]
]

{ #category : 'building' }
AntlrStepBuilder >> lastNameIn: aString [

	| before |
	before := aString findLast: [ :each | (each isAlphaNumeric or: [ each = $_ ]) not ].
	^ aString allButFirst: before
]

{ #category : 'building' }
AntlrStepBuilder >> looksOf: aDecisionState [
	"Answer the tokens each alternative begins with, or nil when one token is not enough to decide."

	^ compiled decisionLooks at: aDecisionState decision + 1
]

{ #category : 'accessing' }
AntlrStepBuilder >> network [

	^ network
]

{ #category : 'accessing' }
AntlrStepBuilder >> network: anObject [

	network := anObject
]

{ #category : 'building' }
AntlrStepBuilder >> operatorStepFor: anAlternative [

	| left label |
	left := anAlternative leftOperand.
	label := left labelToken ifNotNil: [ :token |
			         rule labels at: token text put: left isList.
			         token text ].
	^ AntlrOperatorStep new
		  label: anAlternative labelName;
		  leftLabel: label;
		  isLeftList: left isList;
		  startState: rule startState;
		  steps: (self stepsOf: anAlternative);
		  yourself
]

{ #category : 'building' }
AntlrStepBuilder >> operatorsOf: anAlternative [
	"A left-recursive rule is a block with its first operands, then a loop over its operators."

	| operands star operators |
	operands := anAlternative elements first.
	star := anAlternative elements second.
	operators := star block.
	^ AntlrAlternativeStep new
		  number: 1;
		  steps: {
				  (self
					   choiceOf: (operands alternatives collect: [ :each |
									    AntlrAlternativeStep new
										    label: each labelName;
										    steps: (self stepsOf: each);
										    yourself ])
					   at: operands).
				  (AntlrOperatorLoopStep new
					   state: star state number;
					   loopBackState: star state loopBackState number;
					   decision: star state decision;
					   isGreedy: true;
					   step: (self choiceOf: (operators alternatives collect: [ :each | self operatorStepFor: each ]) at: operators);
					   yourself) };
		  yourself
]

{ #category : 'accessing' }
AntlrStepBuilder >> rule [

	^ rule
]

{ #category : 'accessing' }
AntlrStepBuilder >> rule: anObject [

	rule := anObject
]

{ #category : 'building' }
AntlrStepBuilder >> ruleBody: aBlock [
	"The alternatives of a rule have a number and a label."

	| steps |
	steps := aBlock alternatives collectWithIndex: [ :each :index |
			         AntlrAlternativeStep new
				         number: index;
				         label: each labelName;
				         steps: (self stepsOf: each);
				         yourself ].
	^ self choiceOf: steps at: aBlock
]

{ #category : 'accessing' }
AntlrStepBuilder >> rules [

	^ rules
]

{ #category : 'accessing' }
AntlrStepBuilder >> rules: anObject [

	rules := anObject
]

{ #category : 'building' }
AntlrStepBuilder >> stepsOf: anAlternative [

	^ (anAlternative elements collect: [ :each | self visit: each ] as: OrderedCollection)
		  reject: [ :each | each isNil ]
		  thenCollect: [ :each | each ]
]

{ #category : 'building' }
AntlrStepBuilder >> tokenStepAt: aState [

	^ AntlrTokenStep new
		  state: aState number;
		  type: aState firstTransition labelSet min;
		  yourself
]

{ #category : 'visiting' }
AntlrStepBuilder >> visitAction: anAction [
	"Answer nil for an action that does nothing."

	| block |
	block := code actions at: anAction index ifAbsent: [ nil ].
	block ifNil: [ ^ nil ].
	^ AntlrActionStep new
		  block: block;
		  yourself
]

{ #category : 'visiting' }
AntlrStepBuilder >> visitAlternative: anAlternative [

	^ AntlrSequenceStep new
		  steps: (self stepsOf: anAlternative);
		  yourself
]

{ #category : 'visiting' }
AntlrStepBuilder >> visitBlock: aBlock [

	^ self choiceOf: (self alternativesOf: aBlock) at: aBlock
]

{ #category : 'visiting' }
AntlrStepBuilder >> visitLabel: aLabel [

	rule labels at: aLabel label text put: aLabel isList.
	^ AntlrLabelStep new
		  name: aLabel label text;
		  isList: aLabel isList;
		  step: (self visit: aLabel element);
		  yourself
]

{ #category : 'visiting' }
AntlrStepBuilder >> visitLiteral: aLiteral [

	^ self tokenStepAt: aLiteral state
]

{ #category : 'visiting' }
AntlrStepBuilder >> visitOptional: anOptional [

	| looks |
	looks := self looksOf: anOptional state.
	^ (looks
		   ifNil: [
				   AntlrOptionalStep new
					   isGreedy: anOptional isGreedy;
					   yourself ]
		   ifNotNil: [
				   AntlrTokenOptionalStep new
					   looks: looks allButLast;
					   yourself ])
		  state: anOptional state number;
		  decision: anOptional state decision;
		  steps: (self alternativesOf: anOptional block);
		  yourself
]

{ #category : 'visiting' }
AntlrStepBuilder >> visitPlus: aPlus [

	| looks |
	looks := self looksOf: aPlus state.
	^ (looks ifNil: [ AntlrPlusStep new ] ifNotNil: [
				   AntlrTokenPlusStep new
					   look: looks first;
					   yourself ])
		  state: aPlus block state number;
		  loopBackState: aPlus state number;
		  decision: aPlus state decision;
		  isGreedy: aPlus isGreedy;
		  step: (self visit: aPlus block);
		  yourself
]

{ #category : 'visiting' }
AntlrStepBuilder >> visitPrecedence: aPrecedence [

	^ AntlrPrecedenceStep new
		  state: aPrecedence state number;
		  precedence: aPrecedence precedence;
		  yourself
]

{ #category : 'visiting' }
AntlrStepBuilder >> visitPredicate: aPredicate [

	| message |
	message := code messageOf: aPredicate.
	^ AntlrPredicateStep new
		  state: aPredicate state number;
		  index: aPredicate index;
		  text: aPredicate text;
		  message: (message isString
				   ifTrue: [ [ message ] ]
				   ifFalse: [ message ]);
		  yourself
]

{ #category : 'visiting' }
AntlrStepBuilder >> visitRule: aRule [

	rule := rules at: aRule name.
	rule
		beginning: (code ruleBlockAs: #init of: aRule);
		ending: (code ruleBlockAs: #after of: aRule);
		handler: (code ruleBlockAs: #catch of: aRule);
		final: (code ruleBlockAs: #finally of: aRule).
	rule body: (aRule isLeftRecursive
			 ifTrue: [ self operatorsOf: aRule block alternatives first ]
			 ifFalse: [ self ruleBody: aRule block ]).
	^ rule
]

{ #category : 'visiting' }
AntlrStepBuilder >> visitRuleCall: aCall [

	^ AntlrCallStep new
		  state: aCall state number;
		  rule: (rules at: aCall name);
		  precedence: aCall state firstTransition precedence;
		  arguments: (code arguments at: aCall ifAbsent: [ nil ]);
		  yourself
]

{ #category : 'visiting' }
AntlrStepBuilder >> visitSet: aSet [

	^ AntlrSetStep new
		  state: aSet state number;
		  transition: aSet state firstTransition;
		  yourself
]

{ #category : 'visiting' }
AntlrStepBuilder >> visitStar: aStar [

	| looks |
	looks := self looksOf: aStar state.
	^ (looks ifNil: [ AntlrStarStep new ] ifNotNil: [
				   AntlrTokenStarStep new
					   look: looks first;
					   yourself ])
		  state: aStar state number;
		  loopBackState: aStar state loopBackState number;
		  decision: aStar state decision;
		  isGreedy: aStar isGreedy;
		  step: (self visit: aStar block);
		  yourself
]

{ #category : 'visiting' }
AntlrStepBuilder >> visitToken: aToken [

	^ self tokenStepAt: aToken state
]

{ #category : 'visiting' }
AntlrStepBuilder >> visitWildcard: aWildcard [

	^ AntlrWildcardStep new
		  state: aWildcard state number;
		  yourself
]
