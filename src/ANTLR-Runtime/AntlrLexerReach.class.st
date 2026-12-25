"
I collect all the places that a lexer can be in after the next character, or at the beginning of a token.

Internal representation
	network: the network of the lexer grammar
	lexer: the lexer that runs, for its predicates
	isSpeculative: whether the character was seen but not yet consumed
	isAtEnd: whether the end of the source was matched
	reached: the configurations, in the order of the rules
	known: the same ones, to find them
	isUncertain: whether a predicate had a say. The result is then good for this place only.
"
Class {
	#name : 'AntlrLexerReach',
	#superclass : 'Object',
	#instVars : [
		'network',
		'lexer',
		'isSpeculative',
		'isAtEnd',
		'reached',
		'known',
		'isUncertain'
	],
	#category : 'ANTLR-Runtime-Lexing',
	#package : 'ANTLR-Runtime',
	#tag : 'Lexing'
}

{ #category : 'private' }
AntlrLexerReach >> add: aConfiguration [

	(known includes: aConfiguration) ifTrue: [ ^ self ].
	known add: aConfiguration.
	reached add: aConfiguration
]

{ #category : 'running' }
AntlrLexerReach >> beginAt: aModeState stack: aStack [
	"Collect the places before the first character of a token."

	aModeState transitions doWithIndex: [ :each :index |
			self
				enter: (AntlrLexerConfiguration new
						 goTo: each target;
						 alternative: index;
						 stack: aStack;
						 yourself)
				afterEnd: false ]
]

{ #category : 'private' }
AntlrLexerReach >> enter: aConfiguration afterEnd: aBoolean [
	"Collect aConfiguration and all the places that it leads to without a character. aBoolean tells whether its rule has reached its end already. Answer whether it has now."

	| isFinished |
	aConfiguration state isRuleStop ifTrue: [ ^ self leave: aConfiguration afterEnd: aBoolean ].
	(aConfiguration state epsilonOnly or: [ aBoolean and: [ aConfiguration isAfterNonGreedy ] ]) ifFalse: [ self add: aConfiguration ].
	isFinished := aBoolean.
	aConfiguration state transitions do: [ :each |
		(self follow: each from: aConfiguration) ifNotNil: [ :next | isFinished := self enter: next afterEnd: isFinished ] ].
	^ isFinished
]

{ #category : 'private' }
AntlrLexerReach >> follow: aTransition from: aConfiguration [
	"Answer the place after a transition that takes no character, or nil when it cannot be followed."

	aTransition isRule ifTrue: [
		^ aConfiguration moveTo: aTransition target stack: (aConfiguration stack pushReturnTo: aTransition followState number) ].
	aTransition isAction ifTrue: [ ^ self followAction: aTransition from: aConfiguration ].
	aTransition isPredicate ifTrue: [
			isUncertain := true.
			(lexer accepts: aTransition isSpeculative: isSpeculative) ifFalse: [ ^ nil ] ].
	(aTransition isEpsilon or: [ isAtEnd and: [ aTransition matches: -1 upTo: 16r10FFFF ] ]) ifFalse: [ ^ nil ].
	^ aConfiguration moveTo: aTransition target
]

{ #category : 'private' }
AntlrLexerReach >> followAction: aTransition from: aConfiguration [
	"The actions of a fragment do not run."

	^ aConfiguration stack isRoot
		  ifTrue: [
				  aConfiguration
					  moveTo: aTransition target
					  actions:
					  ((aConfiguration actions ifNil: [ AntlrLexerActionList new ]) copyWith:
						   (network lexerActions at: aTransition actionIndex + 1)) ]
		  ifFalse: [ aConfiguration moveTo: aTransition target ]
]

{ #category : 'private' }
AntlrLexerReach >> go: aConfiguration over: aSymbol afterEnd: aBoolean [
	"Answer whether the end of the rule was reached."

	aConfiguration state transitions do: [ :each |
			(each matches: aSymbol upTo: 16r10FFFF) ifTrue: [
					| next |
					next := aConfiguration moveTo: each target.
					next actions ifNotNil: [ :list | next actions: (list at: lexer position - lexer matchStart) ].
					(self enter: next afterEnd: aBoolean) ifTrue: [ ^ true ] ] ].
	^ false
]

{ #category : 'running' }
AntlrLexerReach >> goFrom: configurations over: aSymbol [
	"Collect the places after aSymbol. Once a rule has reached its end, its places after a non-greedy loop are given up: that is what makes the loop stop."

	| finished |
	isSpeculative := true.
	isAtEnd := aSymbol = -1.
	configurations do: [ :each |
			(each alternative = finished and: [ each isAfterNonGreedy ]) ifFalse: [
				(self go: each over: aSymbol afterEnd: each alternative = finished) ifTrue: [ finished := each alternative ] ] ]
]

{ #category : 'initialization' }
AntlrLexerReach >> initialize [

	super initialize.
	reached := OrderedCollection new.
	known := Set new.
	isSpeculative := isAtEnd := isUncertain := false
]

{ #category : 'accessing' }
AntlrLexerReach >> isAtEnd [

	^ isAtEnd
]

{ #category : 'accessing' }
AntlrLexerReach >> isAtEnd: anObject [

	isAtEnd := anObject
]

{ #category : 'accessing' }
AntlrLexerReach >> isSpeculative [

	^ isSpeculative
]

{ #category : 'accessing' }
AntlrLexerReach >> isSpeculative: anObject [

	isSpeculative := anObject
]

{ #category : 'accessing' }
AntlrLexerReach >> isUncertain [

	^ isUncertain
]

{ #category : 'accessing' }
AntlrLexerReach >> isUncertain: anObject [

	isUncertain := anObject
]

{ #category : 'accessing' }
AntlrLexerReach >> known [

	^ known
]

{ #category : 'accessing' }
AntlrLexerReach >> known: anObject [

	known := anObject
]

{ #category : 'private' }
AntlrLexerReach >> leave: aConfiguration afterEnd: aBoolean [
	"The rule ends: go on in the one that called it, or keep the end of the token."

	| stack |
	stack := aConfiguration stack.
	stack isRoot ifTrue: [
			self add: aConfiguration.
			^ true ].
	^ self enter: (aConfiguration moveTo: (network stateAt: stack topReturnState) stack: stack parents first) afterEnd: aBoolean
]

{ #category : 'accessing' }
AntlrLexerReach >> lexer [

	^ lexer
]

{ #category : 'accessing' }
AntlrLexerReach >> lexer: anObject [

	lexer := anObject
]

{ #category : 'accessing' }
AntlrLexerReach >> network [

	^ network
]

{ #category : 'accessing' }
AntlrLexerReach >> network: anObject [

	network := anObject
]

{ #category : 'accessing' }
AntlrLexerReach >> reached [

	^ reached
]

{ #category : 'accessing' }
AntlrLexerReach >> reached: anObject [

	reached := anObject
]
