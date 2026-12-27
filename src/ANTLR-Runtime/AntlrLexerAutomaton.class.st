"
I find the states of a lexer when they are needed, and keep them. All the lexers of a grammar share me, so the second text is read faster than the first.

I follow the algorithm that ANTLR 4 describes for its lexers: go through the network of the grammar with all the rules at once. The longest token wins, and among tokens of one length the first rule.

Internal representation
	network: the network of the lexer grammar
	actions, predicates: the blocks that stand for the code in the grammar
	classes: the classes of its characters
	root: the empty stack
	starts: the first state of each mode, or nil
	states: the states I have made, by their configurations
	failure: the state that stands for no way to go on
	mutex: lets one process at a time add a state
"
Class {
	#name : 'AntlrLexerAutomaton',
	#superclass : 'Object',
	#instVars : [
		'network',
		'actions',
		'predicates',
		'classes',
		'root',
		'starts',
		'states',
		'failure',
		'mutex'
	],
	#category : 'ANTLR-Runtime-Lexing',
	#package : 'ANTLR-Runtime',
	#tag : 'Lexing'
}

{ #category : 'accessing' }
AntlrLexerAutomaton >> actions [

	^ actions
]

{ #category : 'accessing' }
AntlrLexerAutomaton >> actions: aCollection [

	actions := aCollection
]

{ #category : 'running' }
AntlrLexerAutomaton >> after: aState over: aClass for: aLexer [
	"Compute the state after a character. aLexer stands before the character."

	^ mutex critical: [
			  | reach next |
			  reach := self newReachFor: aLexer.
			  reach goFrom: aState configurations over: (classes representativeOf: aClass).
			  next := self stateFor: reach.
			  reach isUncertain ifFalse: [ aState targets at: aClass put: next ].
			  next ]
]

{ #category : 'accessing' }
AntlrLexerAutomaton >> classes [

	^ classes
]

{ #category : 'private' }
AntlrLexerAutomaton >> computeStartOf: aMode for: aLexer [

	| reach state |
	reach := self newReachFor: aLexer.
	reach beginAt: (network modeStarts at: aMode + 1) stack: root.
	state := self stateFor: reach.
	reach isUncertain ifFalse: [ starts at: aMode + 1 put: state ].
	^ state
]

{ #category : 'accessing' }
AntlrLexerAutomaton >> failure [

	^ failure
]

{ #category : 'initialization' }
AntlrLexerAutomaton >> network: aNetwork [

	network := aNetwork.
	classes := AntlrCharacterClasses for: aNetwork.
	root := AntlrStack root.
	starts := Array new: aNetwork modeStarts size.
	states := Dictionary new.
	failure := self newState: #(  ).
	mutex := Mutex new
]

{ #category : 'private' }
AntlrLexerAutomaton >> newReachFor: aLexer [

	^ AntlrLexerReach new
		  network: network;
		  lexer: aLexer;
		  yourself
]

{ #category : 'private' }
AntlrLexerAutomaton >> newState: configurations [
	"The first rule that ends here gives the token."

	| state |
	state := AntlrLexerState new
		         configurations: configurations;
		         targets: (Array new: classes size);
		         yourself.
	configurations detect: [ :each | each state isRuleStop ] ifFound: [ :each |
			state
				tokenType: (network ruleTokenTypes at: each state ruleIndex + 1);
				actions: each actions ].
	^ state
]

{ #category : 'accessing' }
AntlrLexerAutomaton >> predicates [

	^ predicates
]

{ #category : 'accessing' }
AntlrLexerAutomaton >> predicates: aCollection [

	predicates := aCollection
]

{ #category : 'running' }
AntlrLexerAutomaton >> startOf: aMode for: aLexer [
	"Answer the state before the first character of a token."

	^ (starts at: aMode + 1) ifNil: [ mutex critical: [ self computeStartOf: aMode for: aLexer ] ]
]

{ #category : 'accessing' }
AntlrLexerAutomaton >> stateCount [

	^ states size
]

{ #category : 'private' }
AntlrLexerAutomaton >> stateFor: aReach [

	| configurations |
	aReach reached ifEmpty: [ ^ failure ].
	configurations := aReach reached asArray.
	^ states at: configurations ifAbsentPut: [ self newState: configurations ]
]
