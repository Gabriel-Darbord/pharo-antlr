"
I build the network of a lexer grammar. Its transitions match code points.
"
Class {
	#name : 'AntlrLexerNetworkBuilder',
	#superclass : 'AntlrNetworkBuilder',
	#instVars : [
		'modeNames',
		'isCaseInsensitive',
		'channelNames',
		'commandReader'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'accessing' }
AntlrLexerNetworkBuilder >> channelNames: aCollection [

	channelNames := aCollection
]

{ #category : 'building' }
AntlrLexerNetworkBuilder >> finish [
	"The start of a mode leads to each of its rules that make a token."

	grammar rules reject: [ :each | each isFragment ] thenDo: [ :each |
		self epsilonFrom: (network modeStarts at: (modeNames indexOf: each modeName)) to: (network ruleStarts at: each index + 1) ].
	AntlrNetworkOptimizer new
		log: log;
		optimize: network.
	network renumberStates.
	self checkLoops
]

{ #category : 'private' }
AntlrLexerNetworkBuilder >> fragmentFor: aLexerAction [
	"The same action has one place in the network, however many rules have it."

	| index |
	index := network lexerActions indexOf: aLexerAction.
	index = 0 ifTrue: [
			network lexerActions add: aLexerAction.
			index := network lexerActions size ].
	^ self fragmentWith: [ :end |
			  (AntlrActionTransition to: end)
				  ruleIndex: rule index;
				  actionIndex: index - 1;
				  yourself ]
]

{ #category : 'accessing' }
AntlrLexerNetworkBuilder >> modeNames: aCollection [

	modeNames := aCollection
]

{ #category : 'private' }
AntlrLexerNetworkBuilder >> newCollector [

	^ AntlrCharacterSetCollector new
		  log: log;
		  isCaseInsensitive: isCaseInsensitive;
		  yourself
]

{ #category : 'building' }
AntlrLexerNetworkBuilder >> prepare [

	super prepare.
	network isLexer: true.
	commandReader := AntlrLexerCommandReader new
		                 log: log;
		                 tokenTable: tokenTable;
		                 modeNames: modeNames;
		                 channelNames: channelNames;
		                 yourself.
	modeNames do: [ :each | network modeStarts add: (network addDecision: (self newState: AntlrTokensStartState)) ].
	network ruleTokenTypes: (grammar rules collect: [ :each | (tokenTable typeOf: each name) ifNil: [ 0 ] ] as: Array)
]

{ #category : 'private' }
AntlrLexerNetworkBuilder >> setOf: anElement [

	^ self newCollector
		  visit: anElement;
		  set
]

{ #category : 'private' }
AntlrLexerNetworkBuilder >> transitionTo: aState forRange: aRange [
	"As in ANTLR, both cases stand in place of the range. A titlecase letter is in neither."

	| set |
	(isCaseInsensitive not or: [ aRange isMatchedInOneCase ]) ifTrue: [
		^ AntlrTransition to: aState matching: (AntlrIntervalSet from: aRange from to: aRange to) ].
	set := AntlrIntervalSet new.
	aRange inBothCases do: [ :each | set addFrom: each from to: each to ].
	^ (AntlrSetTransition to: aState) set: set
]

{ #category : 'visiting' }
AntlrLexerNetworkBuilder >> visitAction: anAction [

	anAction state: nil.
	^ self fragmentFor: (AntlrLexerCustomAction new
			   ruleIndex: rule index;
			   actionIndex: anAction index;
			   yourself)
]

{ #category : 'visiting' }
AntlrLexerNetworkBuilder >> visitAlternative: anAlternative [

	| elements commands |
	elements := super visitAlternative: anAlternative.
	anAlternative commands ifEmpty: [ ^ elements ].
	commands := self chain: (self visitAll: anAlternative commands).
	self epsilonFrom: elements right to: commands left.
	^ AntlrFragment from: elements left to: commands right
]

{ #category : 'visiting' }
AntlrLexerNetworkBuilder >> visitCharacterRange: aRange [

	| collector range |
	collector := self newCollector.
	range := collector rangeOf: aRange.
	range ifNil: [ ^ self emptyFragment ].
	collector warnAbout: range at: aRange token.
	^ self fragmentOf: aRange with: [ :end | self transitionTo: end forRange: range ]
]

{ #category : 'visiting' }
AntlrLexerNetworkBuilder >> visitCharacterSet: aSet [

	| set |
	set := self setOf: aSet.
	^ self fragmentOf: aSet with: [ :end | (AntlrSetTransition to: end) set: set ]
]

{ #category : 'visiting' }
AntlrLexerNetworkBuilder >> visitCommand: aCommand [

	^ (commandReader actionFor: aCommand) ifNil: [ self emptyFragment ] ifNotNil: [ :action | self fragmentFor: action ]
]

{ #category : 'visiting' }
AntlrLexerNetworkBuilder >> visitLiteral: aLiteral [
	"Each character has a state of its own."

	| left right |
	left := right := self newState: AntlrBasicState.
	aLiteral codePoints ifNotNil: [ :codePoints |
			codePoints do: [ :each |
					| next |
					next := self newState: AntlrBasicState.
					right addTransition: (self transitionTo: next forRange: (AntlrCharacterRange from: each to: each)).
					right := next ] ].
	aLiteral state: left.
	^ AntlrFragment from: left to: right
]

{ #category : 'visiting' }
AntlrLexerNetworkBuilder >> visitRule: aRule [

	isCaseInsensitive := (aRule options
		                      at: 'caseInsensitive'
		                      ifPresent: [ :value | value text ]
		                      ifAbsent: [ grammar optionNamed: 'caseInsensitive' ]) = 'true'.
	commandReader beginRule.
	super visitRule: aRule
]

{ #category : 'visiting' }
AntlrLexerNetworkBuilder >> visitSet: aSet [

	| set |
	set := self setOf: aSet.
	^ self fragmentOf: aSet with: [ :end |
			  aSet isInverted
				  ifTrue: [ (AntlrNotSetTransition to: end) set: set ]
				  ifFalse: [ AntlrTransition to: end matching: set ] ]
]

{ #category : 'visiting' }
AntlrLexerNetworkBuilder >> visitToken: aToken [

	aToken name = 'EOF' ifTrue: [ ^ self fragmentOf: aToken with: [ :end | (AntlrAtomTransition to: end) label: -1 ] ].
	^ self fragmentOf: aToken calling: aToken name precedence: 0
]
