"
I remember what I did, so that I can print my states as a lexer of ANTLR does. My own states are for classes of characters, those of ANTLR for characters.

Internal representation
	starts: where each token began, with the state before it
	steps: the state that was computed at a place, by the start of the token and this place
	numbers: the numbers of the states, in the order I found them
"
Class {
	#name : 'AntlrTracingLexer',
	#superclass : 'AntlrLexer',
	#instVars : [
		'starts',
		'steps',
		'numbers'
	],
	#category : 'ANTLR-Conformance-Descriptors',
	#package : 'ANTLR-Conformance',
	#tag : 'Descriptors'
}

{ #category : 'running' }
AntlrTracingLexer >> after: aState over: aClass at: anIndex [

	| next |
	next := super after: aState over: aClass at: anIndex.
	next == automaton failure ifFalse: [ self numberOf: next ].
	steps at: tokenStart -> anIndex put: next.
	^ next
]

{ #category : 'running' }
AntlrTracingLexer >> beginToken [

	super beginToken.
	self numberOf: (automaton startOf: mode for: self).
	starts add: position -> (automaton startOf: mode for: self)
]

{ #category : 'private' }
AntlrTracingLexer >> edges [
	"Go again from the start of each token. Answer for each step the number of a state, the character and the number of the next state."

	^ Array streamContents: [ :edges | starts do: [ :each | self edgesFrom: each value at: each key on: edges ] ]
]

{ #category : 'private' }
AntlrTracingLexer >> edgesFrom: aState at: aPosition on: aStream [

	| state next target |
	state := aState.
	aPosition to: size do: [ :index |
			target := state targets at: (classes classOf: (source at: index) codePoint).
			next := target ifNil: [ steps at: aPosition -> index ifAbsent: [ ^ self ] ].
			next == automaton failure ifTrue: [ ^ self ].
			target ifNotNil: [
					aStream nextPut: {
							(self numberOf: state).
							(source at: index).
							(self numberOf: next) } ].
			state := next ]
]

{ #category : 'initialization' }
AntlrTracingLexer >> initialize [

	super initialize.
	starts := OrderedCollection new.
	steps := Dictionary new.
	numbers := OrderedCollection new
]

{ #category : 'private' }
AntlrTracingLexer >> numberOf: aState [

	^ numbers identityIndexOf: aState ifAbsent: [
			  numbers add: aState.
			  numbers size ]
]

{ #category : 'private' }
AntlrTracingLexer >> printState: aNumber on: aStream [

	| tokenType |
	tokenType := (numbers at: aNumber) tokenType.
	tokenType ifNotNil: [ aStream << ':' ].
	aStream << 's'.
	aStream print: aNumber - 1.
	tokenType ifNotNil: [
			aStream << '=>'.
			aStream print: tokenType ]
]

{ #category : 'printing' }
AntlrTracingLexer >> printStatesOn: aStream [
	"Print each character that led from a state to another one. A step that asked a predicate is not kept, so it is not printed. Nothing is printed when the first state is not kept."

	(automaton keepsStartOf: 0) ifFalse: [ ^ self ].
	(self edges asSet asSortedCollection: [ :a :b | a first < b first or: [ a first = b first and: [ a second <= b second ] ] ]) do: [
			:edge |
			self printState: edge first on: aStream.
			aStream << '-''' << edge second << '''->'.
			self printState: edge third on: aStream.
			aStream lf ]
]
