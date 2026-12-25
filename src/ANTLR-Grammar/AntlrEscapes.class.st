"
I read the escape sequences of the literals of a grammar.

	AntlrEscapes codePointsOf: '''a\n\u{1F600}'''
"
Class {
	#name : 'AntlrEscapes',
	#superclass : 'Object',
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'reading' }
AntlrEscapes class >> codePointAfterBackslash: aCharacter [

	^ aCharacter
		  caseOf: {
				  ([ $n ] -> [ 10 ]).
				  ([ $r ] -> [ 13 ]).
				  ([ $t ] -> [ 9 ]).
				  ([ $b ] -> [ 8 ]).
				  ([ $f ] -> [ 12 ]).
				  ([ $\ ] -> [ 92 ]) }
		  otherwise: [ nil ]
]

{ #category : 'reading' }
AntlrEscapes class >> codePointOf: aLiteral [
	"Answer the code point of a literal that stands for one character, or nil. As in ANTLR, a character outside the first 65,536 counts only when it is written as an escape."

	| points |
	points := self codePointsOf: aLiteral.
	(points isNil or: [ points size ~= 1 ]) ifTrue: [ ^ nil ].
	^ (points first > 16rFFFF and: [ aLiteral second ~= $\ ]) ifFalse: [ points first ]
]

{ #category : 'reading' }
AntlrEscapes class >> codePointsOf: aLiteral [
	"Answer the code points of a literal between quotes, or nil when an escape sequence is wrong."

	| stream |
	stream := (aLiteral copyFrom: 2 to: aLiteral size - 1) readStream.
	^ self joinSurrogates: (Array streamContents: [ :out |
				   [ stream atEnd ] whileFalse: [
						   | next |
						   next := stream next.
						   out nextPut: (next = $\
								    ifTrue: [ (self readEscapeFrom: stream) ifNil: [ ^ nil ] ]
								    ifFalse: [ next asInteger ]) ] ])
]

{ #category : 'writing' }
AntlrEscapes class >> displayFormOf: aLiteral [
	"Answer a literal of a grammar as the messages of a parser show it: with \\ and \' as the character they stand for, and what is not ASCII as an escape sequence."

	| stream |
	stream := (aLiteral copyFrom: 2 to: aLiteral size - 1) readStream.
	^ String streamContents: [ :out |
			  out nextPut: $'.
			  [ stream atEnd ] whileFalse: [
					  | next |
					  next := stream next.
					  next = $\
						  ifTrue: [ self writeDisplayFormOfEscape: stream on: out ]
						  ifFalse: [ self writeDisplayFormOf: next asInteger on: out ] ].
			  out nextPut: $' ]
]

{ #category : 'private' }
AntlrEscapes class >> joinSurrogates: codePoints [
	"Two escape sequences such as \uD835\uDD38 write one character the way Java does."

	| input |
	(codePoints anySatisfy: [ :each | each between: 16rD800 and: 16rDBFF ]) ifFalse: [ ^ codePoints ].
	input := codePoints readStream.
	^ Array streamContents: [ :out |
			  [ input atEnd ] whileFalse: [
					  | next low |
					  next := input next.
					  low := input peek.
					  out nextPut: ((low isNotNil and: [ (next between: 16rD800 and: 16rDBFF) and: [ low between: 16rDC00 and: 16rDFFF ] ])
							   ifTrue: [
									   input next.
									   (next - 16rD800) * 1024 + (low - 16rDC00) + 16r10000 ]
							   ifFalse: [ next ]) ] ]
]

{ #category : 'writing' }
AntlrEscapes class >> literalOf: aCodePoint [
	"Answer how a message shows a character."

	aCodePoint = -1 ifTrue: [ ^ '<EOF>' ].
	^ String streamContents: [ :stream |
			  stream nextPut: $'.
			  self write: aCodePoint on: stream.
			  stream nextPut: $' ]
]

{ #category : 'reading' }
AntlrEscapes class >> readCodePointFrom: aStream [
	"Read the digits of \uXXXX or of \u{X}. Answer nil when they are wrong."

	| digits |
	digits := (aStream peekFor: ${)
		          ifTrue: [ aStream upTo: $} ]
		          ifFalse: [
				          aStream size - aStream position < 4 ifTrue: [ ^ nil ].
				          aStream next: 4 ].
	(digits isNotEmpty and: [ digits allSatisfy: [ :each | each asUppercase digitValue between: 0 and: 15 ] ]) ifFalse: [ ^ nil ].
	^ (Integer readFrom: digits asUppercase base: 16) ifNotNil: [ :value | value <= 16r10FFFF ifTrue: [ value ] ]
]

{ #category : 'reading' }
AntlrEscapes class >> readEscapeFrom: aStream [
	"Read what follows a backslash in a literal. Answer the code point, or nil when this is no escape sequence."

	| next |
	next := aStream next.
	next = $u ifTrue: [ ^ self readCodePointFrom: aStream ].
	next = $' ifTrue: [ ^ next asInteger ].
	^ self codePointAfterBackslash: next
]

{ #category : 'writing' }
AntlrEscapes class >> write: aCodePoint on: aStream [

	| index |
	index := #( 10 13 9 8 12 92 39 ) indexOf: aCodePoint.
	index > 0 ifTrue: [
			^ aStream
				  nextPut: $\;
				  nextPut: ('nrtbf\''' at: index) ].
	(aCodePoint between: 32 and: 126) ifTrue: [ ^ aStream nextPut: aCodePoint asCharacter ].
	aCodePoint > 16rFFFF ifTrue: [ ^ aStream << '\u{' << (aCodePoint printPaddedWith: $0 to: 6 base: 16) << '}' ].
	aStream << '\u' << (aCodePoint printPaddedWith: $0 to: 4 base: 16)
]

{ #category : 'writing' }
AntlrEscapes class >> writeDisplayFormOf: aCodePoint on: aStream [

	(aCodePoint between: 32 and: 126)
		ifTrue: [ aStream nextPut: aCodePoint asCharacter ]
		ifFalse: [ self writeUnicodeEscape: aCodePoint on: aStream ]
]

{ #category : 'writing' }
AntlrEscapes class >> writeDisplayFormOfEscape: aStream on: anOutput [

	| next |
	next := aStream next.
	next = $u ifTrue: [ ^ self writeUnicodeEscape: (self readCodePointFrom: aStream) on: anOutput ].
	('nrtbf' includes: next) ifTrue: [ anOutput nextPut: $\ ].
	anOutput nextPut: next
]

{ #category : 'writing' }
AntlrEscapes class >> writeUnicodeEscape: aCodePoint on: aStream [
	"Characters outside the first 65,536 are written as two surrogates."

	aCodePoint > 16rFFFF ifTrue: [
			self writeUnicodeEscape: aCodePoint - 16r10000 // 1024 + 16rD800 on: aStream.
			^ self writeUnicodeEscape: aCodePoint - 16r10000 \\ 1024 + 16rDC00 on: aStream ].
	aStream << '\u' << (aCodePoint printPaddedWith: $0 to: 4 base: 16)
]
