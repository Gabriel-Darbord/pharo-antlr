"
I am one place that a lexer can be in while it matches a token.

Internal representation
	state: a state of the network
	alternative: the index of the token rule I follow, from 1
	stack: where to go on after the fragments that were called
	actions: an AntlrLexerActionList, or nil
	isAfterNonGreedy: whether the way here went through a non-greedy loop or option
"
Class {
	#name : 'AntlrLexerConfiguration',
	#superclass : 'Object',
	#instVars : [
		'state',
		'alternative',
		'stack',
		'actions',
		'isAfterNonGreedy'
	],
	#category : 'ANTLR-Runtime-Lexing',
	#package : 'ANTLR-Runtime',
	#tag : 'Lexing'
}

{ #category : 'comparing' }
AntlrLexerConfiguration >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self species = anObject species ifFalse: [ ^ false ].
	^ state == anObject state and: [
			  alternative = anObject alternative and: [
				  stack == anObject stack and: [ isAfterNonGreedy = anObject isAfterNonGreedy and: [ actions = anObject actions ] ] ] ]
]

{ #category : 'accessing' }
AntlrLexerConfiguration >> actions [

	^ actions
]

{ #category : 'accessing' }
AntlrLexerConfiguration >> actions: anObject [

	actions := anObject
]

{ #category : 'accessing' }
AntlrLexerConfiguration >> alternative [

	^ alternative
]

{ #category : 'accessing' }
AntlrLexerConfiguration >> alternative: anObject [

	alternative := anObject
]

{ #category : 'private' }
AntlrLexerConfiguration >> goTo: aState [

	state := aState.
	(aState isDecision and: [ aState isNonGreedy ]) ifTrue: [ isAfterNonGreedy := true ]
]

{ #category : 'comparing' }
AntlrLexerConfiguration >> hash [

	^ ((state number hashMultiply bitXor: alternative) hashMultiply bitXor: stack identityHash) bitXor: actions hash
]

{ #category : 'initialization' }
AntlrLexerConfiguration >> initialize [

	super initialize.
	isAfterNonGreedy := false
]

{ #category : 'accessing' }
AntlrLexerConfiguration >> isAfterNonGreedy [

	^ isAfterNonGreedy
]

{ #category : 'accessing' }
AntlrLexerConfiguration >> isAfterNonGreedy: anObject [

	isAfterNonGreedy := anObject
]

{ #category : 'copying' }
AntlrLexerConfiguration >> moveTo: aState [
	"Answer me at another place."

	^ self shallowCopy goTo: aState
]

{ #category : 'copying' }
AntlrLexerConfiguration >> moveTo: aState actions: aList [

	^ (self moveTo: aState) actions: aList
]

{ #category : 'copying' }
AntlrLexerConfiguration >> moveTo: aState stack: aStack [

	^ (self moveTo: aState) stack: aStack
]

{ #category : 'printing' }
AntlrLexerConfiguration >> printOn: aStream [

	aStream << '('.
	state printOn: aStream.
	aStream
		<< ', ';
		print: alternative;
		<< ', ';
		print: stack;
		<< ')'
]

{ #category : 'accessing' }
AntlrLexerConfiguration >> stack [

	^ stack
]

{ #category : 'accessing' }
AntlrLexerConfiguration >> stack: anObject [

	stack := anObject
]

{ #category : 'accessing' }
AntlrLexerConfiguration >> state [

	^ state
]

{ #category : 'accessing' }
AntlrLexerConfiguration >> state: anObject [

	state := anObject
]
