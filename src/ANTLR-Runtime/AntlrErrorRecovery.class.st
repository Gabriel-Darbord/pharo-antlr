"
I decide what a parser does with a token that it does not expect. I say what is wrong, and find a place where it can go on, so that one mistake gives one message.

A subclass can do something else: give one to the parser with recovery:.

Internal representation
	parser: the parser
	isRecovering: whether no token was matched since the last error. Then I say nothing more.
	lastErrorPosition: where the last error was
	lastErrorStates: the states that had an error there
	deferredContext, deferredState: where an unexpected token was first seen, while the rule could still end without it
"
Class {
	#name : 'AntlrErrorRecovery',
	#superclass : 'Object',
	#instVars : [
		'parser',
		'isRecovering',
		'lastErrorPosition',
		'lastErrorStates',
		'deferredContext',
		'deferredState'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrErrorRecovery >> deferredContext [

	^ deferredContext
]

{ #category : 'accessing' }
AntlrErrorRecovery >> deferredState [

	^ deferredState
]

{ #category : 'reporting' }
AntlrErrorRecovery >> expectedNames [

	^ parser vocabulary displayStringForAll: parser expected
]

{ #category : 'recovering' }
AntlrErrorRecovery >> followers [
	"Answer what can come after the rules that are open."

	| result |
	result := AntlrIntervalSet new.
	parser context callersDo: [ :state | result addAll: (parser automaton lookAfterCallAt: state) tokens ].
	^ result
]

{ #category : 'initialization' }
AntlrErrorRecovery >> initialize [

	super initialize.
	isRecovering := false
]

{ #category : 'accessing' }
AntlrErrorRecovery >> isRecovering [

	^ isRecovering
]

{ #category : 'testing' }
AntlrErrorRecovery >> isTokenMissing [
	"Answer whether the next token could follow the expected one."

	| after |
	after := (parser automaton network stateAt: parser state) firstTransition target.
	^ (parser expectedAt: after number in: parser context) includes: parser tokens nextType
]

{ #category : 'accessing' }
AntlrErrorRecovery >> lastErrorPosition [

	^ lastErrorPosition
]

{ #category : 'accessing' }
AntlrErrorRecovery >> lastErrorStates [

	^ lastErrorStates
]

{ #category : 'events' }
AntlrErrorRecovery >> matched [
	"A token was matched, so the error before it is over."

	isRecovering := false.
	lastErrorStates := nil.
	lastErrorPosition := nil
]

{ #category : 'private' }
AntlrErrorRecovery >> mismatch [

	deferredContext ifNil: [
			^ AntlrInputMismatch new
				  parser: parser;
				  yourself ].
	^ AntlrInputMismatch new
		  parser: parser state: deferredState context: deferredContext;
		  yourself
]

{ #category : 'private' }
AntlrErrorRecovery >> mismatchHere [

	^ AntlrInputMismatch new
		  parser: parser;
		  yourself
]

{ #category : 'recovering' }
AntlrErrorRecovery >> missingToken [
	"Make up the token that is missing. It has the place of the next token, or of the last one at the end of the source."

	| expected type place |
	expected := parser expected.
	type := expected isEmpty
		        ifTrue: [ 0 ]
		        ifFalse: [ expected min ].
	place := parser tokens next.
	place isEnd ifTrue: [ place := parser tokens previous ifNil: [ place ] ].
	^ AntlrToken new
		  source: place source;
		  type: type;
		  channel: 0;
		  start: 0;
		  stop: 0;
		  line: place line;
		  column: place column;
		  index: 0;
		  text: ('<missing {1}>' format: { (parser vocabulary displayNameAt: type) });
		  yourself
]

{ #category : 'accessing' }
AntlrErrorRecovery >> parser [

	^ parser
]

{ #category : 'accessing' }
AntlrErrorRecovery >> parser: anObject [

	parser := anObject
]

{ #category : 'recovering' }
AntlrErrorRecovery >> recoverFrom: anError [
	"Skip tokens until one that can follow one of the rules that are open. When I come to the same place twice, skip at least one, or the parser would never end."

	(lastErrorPosition = parser tokens position and: [ lastErrorStates includes: parser state ]) ifTrue: [ parser consume ].
	lastErrorPosition := parser tokens position.
	lastErrorStates ifNil: [ lastErrorStates := Set new ].
	lastErrorStates add: parser state.
	self skipUntil: self followers
]

{ #category : 'recovering' }
AntlrErrorRecovery >> recoverInline [
	"The next token is not the expected one. Answer the token to go on with: the one behind it, or one that I make up. Else signal an error, which ends the rule."

	self skipUnexpected ifNotNil: [ :token |
			parser consume.
			^ token ].
	self isTokenMissing ifTrue: [
			self reportMissing.
			^ self missingToken ].
	^ self mismatch signal
]

{ #category : 'reporting' }
AntlrErrorRecovery >> report: anError [

	isRecovering ifTrue: [ ^ self ].
	isRecovering := true.
	parser reportError: anError messageText at: anError token
]

{ #category : 'reporting' }
AntlrErrorRecovery >> reportMissing [

	isRecovering ifTrue: [ ^ self ].
	isRecovering := true.
	parser
		reportError: (String streamContents: [ :stream |
					 stream << 'missing ' << self expectedNames << ' at '.
					 parser printToken: parser tokens next on: stream ])
		at: parser tokens next
]

{ #category : 'reporting' }
AntlrErrorRecovery >> reportUnexpected [

	isRecovering ifTrue: [ ^ self ].
	isRecovering := true.
	parser
		reportError: (String streamContents: [ :stream |
					 stream << 'extraneous input '.
					 parser printToken: parser tokens next on: stream.
					 stream << ' expecting ' << self expectedNames ])
		at: parser tokens next
]

{ #category : 'recovering' }
AntlrErrorRecovery >> skipToNextIteration [

	| wanted |
	self reportUnexpected.
	wanted := AntlrIntervalSet new.
	wanted addAll: parser expected.
	wanted addAll: self followers.
	self skipUntil: wanted
]

{ #category : 'recovering' }
AntlrErrorRecovery >> skipUnexpected [
	"Skip the next token if the one behind it is expected. Answer that one, or nil."

	(parser expected includes: (parser tokens typeAt: parser tokens position + 1)) ifFalse: [ ^ nil ].
	self reportUnexpected.
	parser consume.
	self matched.
	^ parser tokens next
]

{ #category : 'recovering' }
AntlrErrorRecovery >> skipUntil: aTokenSet [

	[ parser tokens next isEnd or: [ aTokenSet includes: parser tokens nextType ] ] whileFalse: [ parser consume ]
]

{ #category : 'recovering' }
AntlrErrorRecovery >> synchronize [
	"Before a choice and after each iteration of a loop, make sure that the next token can be read here."

	| state look |
	isRecovering ifTrue: [ ^ self ].
	state := parser automaton network stateAt: parser state.
	look := parser automaton lookAt: state.
	(look tokens includes: parser tokens nextType) ifTrue: [
			deferredContext := nil.
			deferredState := nil.
			^ self ].
	look reachesEnd ifTrue: [
			deferredContext ifNil: [
					deferredContext := parser context.
					deferredState := parser state ].
			^ self ].
	state isLoopBack
		ifTrue: [ self skipToNextIteration ]
		ifFalse: [ self skipUnexpected ifNil: [ self mismatchHere signal ] ]
]
