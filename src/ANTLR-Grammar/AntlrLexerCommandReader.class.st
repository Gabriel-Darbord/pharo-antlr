"
I turn the commands of a lexer rule, as in -> skip or -> pushMode(INSIDE), into lexer actions.

	AntlrLexerCommandReader new
		log: aProblemLog;
		tokenTable: aTokenTable;
		modeNames: #( 'DEFAULT_MODE' 'INSIDE' );
		channelNames: #( 'COMMENTS' );
		actionFor: aCommandNode
"
Class {
	#name : 'AntlrLexerCommandReader',
	#superclass : 'Object',
	#instVars : [
		'log',
		'tokenTable',
		'modeNames',
		'channelNames',
		'commandNames'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'private' }
AntlrLexerCommandReader >> actionClasses [

	^ {
		  ('mode' -> AntlrLexerModeAction).
		  ('pushMode' -> AntlrLexerPushModeAction).
		  ('type' -> AntlrLexerTypeAction).
		  ('channel' -> AntlrLexerChannelAction) } asDictionary
]

{ #category : 'reading' }
AntlrLexerCommandReader >> actionFor: aCommand [
	"Answer the action, or nil when the command is wrong."

	| action |
	self checkRepetitionOf: aCommand.
	commandNames add: aCommand name.
	action := self simpleActionFor: aCommand.
	action ifNil: [ ^ self actionWithArgumentFor: aCommand ].
	aCommand argument ifNil: [ ^ action ].
	self
		error: 151
		at: aCommand token
		message: 'the command {1} takes no argument'
		with: aCommand name.
	^ nil
]

{ #category : 'private' }
AntlrLexerCommandReader >> actionWithArgumentFor: aCommand [

	| actionClass |
	actionClass := self actionClasses at: (self kindOf: aCommand) ifAbsent: [
			               self
				               error: 149
				               at: aCommand token
				               message: 'there is no command {1}'
				               with: aCommand name.
			               ^ nil ].
	aCommand argument ifNil: [
			self
				error: 150
				at: aCommand token
				message: 'the command {1} needs an argument'
				with: aCommand name.
			^ nil ].
	^ (self valueOf: aCommand) ifNotNil: [ :value | actionClass value: value ]
]

{ #category : 'reading' }
AntlrLexerCommandReader >> beginRule [
	"Forget the commands of the last rule."

	commandNames := OrderedCollection new
]

{ #category : 'private' }
AntlrLexerCommandReader >> channelAt: aToken [
	"The channels of the grammar come after the two that every grammar has."

	| index |
	aToken text = 'HIDDEN' ifTrue: [ ^ 1 ].
	aToken text = 'DEFAULT_TOKEN_CHANNEL' ifTrue: [ ^ 0 ].
	(self isReserved: aToken as: 'channel' code: 172) ifTrue: [ ^ nil ].
	index := channelNames indexOf: aToken text.
	^ index > 0
		  ifTrue: [ index + 1 ]
		  ifFalse: [ self numberAt: aToken as: 'channel' code: 177 ]
]

{ #category : 'accessing' }
AntlrLexerCommandReader >> channelNames: aCollection [

	channelNames := aCollection
]

{ #category : 'checking' }
AntlrLexerCommandReader >> checkRepetitionOf: aCommand [

	| name |
	name := aCommand name.
	(#( 'pushMode' 'popMode' ) includes: name) ifTrue: [ ^ self ].
	(commandNames includes: name) ifTrue: [
		log warning: 178 at: aCommand token message: ('the command {1} is here twice' format: { name }) ].
	(self commandsAgainst: name) detect: [ :each | commandNames includes: each ] ifFound: [ :other |
			log warning: 179 at: aCommand token message: ('the commands {1} and {2} do not go together' format: {
						 other.
						 name }) ]
]

{ #category : 'checking' }
AntlrLexerCommandReader >> commandsAgainst: aName [

	^ aName
		  caseOf: {
				  ([ 'skip' ] -> [ #( 'more' 'type' 'channel' ) ]).
				  ([ 'more' ] -> [ #( 'skip' 'type' 'channel' ) ]).
				  ([ 'type' ] -> [ #( 'more' 'skip' ) ]).
				  ([ 'channel' ] -> [ #( 'more' 'skip' ) ]) }
		  otherwise: [ #(  ) ]
]

{ #category : 'private' }
AntlrLexerCommandReader >> error: aCode at: aToken message: aString with: aName [

	log error: aCode at: aToken message: (aString format: { aName })
]

{ #category : 'initialization' }
AntlrLexerCommandReader >> initialize [

	super initialize.
	self beginRule
]

{ #category : 'private' }
AntlrLexerCommandReader >> isReserved: aToken as: aKind code: aCode [

	(AntlrGrammarChecker reservedNames includes: aToken text) ifFalse: [ ^ false ].
	self
		error: aCode
		at: aToken
		message: 'the name {1} is reserved, and is no ' , aKind
		with: aToken text.
	^ true
]

{ #category : 'private' }
AntlrLexerCommandReader >> kindOf: aCommand [
	"The ANTLR tool also takes a command that begins with an uppercase letter, and grammars have such commands."

	^ aCommand name uncapitalized
]

{ #category : 'accessing' }
AntlrLexerCommandReader >> log: aLog [

	log := aLog
]

{ #category : 'private' }
AntlrLexerCommandReader >> modeAt: aToken [

	| index |
	aToken text = 'DEFAULT_MODE' ifTrue: [ ^ 0 ].
	(self isReserved: aToken as: 'mode' code: 173) ifTrue: [ ^ nil ].
	index := modeNames indexOf: aToken text.
	^ index > 0
		  ifTrue: [ index - 1 ]
		  ifFalse: [ self numberAt: aToken as: 'mode' code: 176 ]
]

{ #category : 'accessing' }
AntlrLexerCommandReader >> modeNames: aCollection [

	modeNames := aCollection
]

{ #category : 'private' }
AntlrLexerCommandReader >> numberAt: aToken as: aKind code: aCode [
	"A number may stand in the place of a name."

	(aToken text allSatisfy: [ :each | each isDigit ]) ifTrue: [ ^ aToken text asInteger ].
	self
		error: aCode
		at: aToken
		message: (String streamContents: [ :stream | stream << 'there is no ' << aKind << ' {1}' ])
		with: aToken text.
	^ nil
]

{ #category : 'private' }
AntlrLexerCommandReader >> simpleActionFor: aCommand [

	^ (self kindOf: aCommand)
		  caseOf: {
				  ([ 'skip' ] -> [ AntlrLexerSkipAction new ]).
				  ([ 'more' ] -> [ AntlrLexerMoreAction new ]).
				  ([ 'popMode' ] -> [ AntlrLexerPopModeAction new ]) }
		  otherwise: [ nil ]
]

{ #category : 'accessing' }
AntlrLexerCommandReader >> tokenTable: aTokenTable [

	tokenTable := aTokenTable
]

{ #category : 'private' }
AntlrLexerCommandReader >> typeAt: aToken [

	aToken text = 'EOF' ifTrue: [ ^ -1 ].
	(self isReserved: aToken as: 'token' code: 171) ifTrue: [ ^ nil ].
	^ (tokenTable typeOf: aToken text) ifNil: [ self numberAt: aToken as: 'token' code: 175 ]
]

{ #category : 'private' }
AntlrLexerCommandReader >> valueOf: aCommand [

	^ (self kindOf: aCommand)
		  caseOf: {
				  ([ 'type' ] -> [ self typeAt: aCommand argument ]).
				  ([ 'channel' ] -> [ self channelAt: aCommand argument ]) }
		  otherwise: [ self modeAt: aCommand argument ]
]
