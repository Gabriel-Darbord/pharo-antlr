"
I read a set of characters between brackets, as in [a-z\p{Lu}\u{1F600}].

	AntlrCharacterSetReader new
		log: aProblemLog;
		isCaseInsensitive: false;
		read: aCharacterSetNode

previous is the code point that I have read but not added yet, because a hyphen may follow it. rangeStart is the code point before a hyphen.
"
Class {
	#name : 'AntlrCharacterSetReader',
	#superclass : 'AntlrCharacterSetCollector',
	#instVars : [
		'node',
		'stream',
		'previous',
		'rangeStart',
		'isAfterProperty'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'reading' }
AntlrCharacterSetReader >> addCodePoint: aCodePoint [

	rangeStart ifNil: [
			self flush.
			^ previous := aCodePoint ].
	rangeStart > aCodePoint
		ifTrue: [
				log error: 174 at: node token message: ('the range {1}..{2} is empty: its first character comes after its last one' format: {
							 (AntlrEscapes literalOf: rangeStart).
							 (AntlrEscapes literalOf: aCodePoint) }) ]
		ifFalse: [ self addRange: (AntlrCharacterRange from: rangeStart to: aCodePoint) at: node token ].
	rangeStart := nil
]

{ #category : 'reading' }
AntlrCharacterSetReader >> beginRange [

	isAfterProperty ifTrue: [ self refusePropertyInRange ].
	rangeStart := previous.
	previous := nil
]

{ #category : 'reading' }
AntlrCharacterSetReader >> flush [
	"Add the last code point: nothing can make a range of it any more."

	previous ifNotNil: [ self add: previous at: node token ].
	previous := nil.
	isAfterProperty := false
]

{ #category : 'initialization' }
AntlrCharacterSetReader >> initialize [

	super initialize.
	isAfterProperty := false
]

{ #category : 'testing' }
AntlrCharacterSetReader >> isBetweenEnds [
	"Answer whether the hyphen I have read stands between two elements. Otherwise it is a character like any other."

	^ rangeStart isNil and: [ stream atEnd not and: [ previous isNotNil or: [ isAfterProperty ] ] ]
]

{ #category : 'reading' }
AntlrCharacterSetReader >> read: aCharacterSetNode [
	"Answer the set. It is empty when something in it is wrong."

	node := aCharacterSetNode.
	stream := (node text copyFrom: 2 to: node text size - 1) readStream.
	[
		[ stream atEnd ] whileFalse: [ self readElement ].
		self flush ]
		on: AntlrGrammarSyntaxError
		do: [ :error | ^ AntlrIntervalSet new ].
	set isEmpty ifTrue: [ log error: 174 at: node token message: 'a set of characters cannot be empty' ].
	^ set
]

{ #category : 'reading' }
AntlrCharacterSetReader >> readElement [

	| next |
	next := stream next.
	next = $\ ifTrue: [ ^ self readEscape ].
	(next = $- and: [ self isBetweenEnds ])
		ifTrue: [ self beginRange ]
		ifFalse: [ self addCodePoint: next asInteger ]
]

{ #category : 'reading' }
AntlrCharacterSetReader >> readEscape [

	| position next codePoint |
	position := stream position.
	next := stream next.
	(next = $p or: [ next = $P ]) ifTrue: [ ^ self readPropertyFrom: position isInverted: next = $P ].
	codePoint := next = $u
		             ifTrue: [ AntlrEscapes readCodePointFrom: stream ]
		             ifFalse: [
				             (next = $] or: [ next = $- ])
					             ifTrue: [ next asInteger ]
					             ifFalse: [ AntlrEscapes codePointAfterBackslash: next ] ].
	codePoint ifNil: [ self refuseEscapeFrom: position ].
	self addCodePoint: codePoint
]

{ #category : 'reading' }
AntlrCharacterSetReader >> readPropertyFrom: aPosition isInverted: aBoolean [

	| characters |
	characters := (stream peekFor: ${) ifTrue: [ AntlrUnicode charactersOf: (stream upTo: $}) ].
	characters ifNil: [ self refuseEscapeFrom: aPosition ].
	rangeStart ifNotNil: [ self refusePropertyInRange ].
	self flush.
	set addAll: (aBoolean
			 ifTrue: [ characters complementFrom: 0 to: 16r10FFFF ]
			 ifFalse: [ characters ]).
	isAfterProperty := true
]

{ #category : 'private' }
AntlrCharacterSetReader >> refuse: aCode message: aString [

	log error: aCode at: node token message: aString.
	AntlrGrammarSyntaxError signal
]

{ #category : 'private' }
AntlrCharacterSetReader >> refuseEscapeFrom: aPosition [

	self refuse: 156 message: 'there is no escape sequence ' , (stream contents copyFrom: aPosition to: stream position)
]

{ #category : 'private' }
AntlrCharacterSetReader >> refusePropertyInRange [

	self refuse: 182 message: ('a Unicode property cannot begin or end a range, as in {1}' format: { node text })
]
