"
I am a range of code points in a lexer rule. I know what to match in its place when letter case makes no difference.

	(AntlrCharacterRange from: 97 to: 122) isMatchedInOneCase

As in ANTLR, a range counts in both cases only when both its ends are letters of the same case, and when the range between them has the same length in the other case.
"
Class {
	#name : 'AntlrCharacterRange',
	#superclass : 'Object',
	#instVars : [
		'from',
		'to'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'instance creation' }
AntlrCharacterRange class >> from: aCodePoint to: anotherCodePoint [

	^ self new
		  from: aCodePoint to: anotherCodePoint;
		  yourself
]

{ #category : 'converting' }
AntlrCharacterRange >> collect: aBlock [
	"Answer the range between what aBlock answers for my ends."

	^ self class from: (aBlock value: from) to: (aBlock value: to)
]

{ #category : 'accessing' }
AntlrCharacterRange >> from [

	^ from
]

{ #category : 'initialization' }
AntlrCharacterRange >> from: aCodePoint to: anotherCodePoint [

	from := aCodePoint.
	to := anotherCodePoint
]

{ #category : 'converting' }
AntlrCharacterRange >> inBothCases [
	"Answer the ranges to match in my place when letter case makes no difference."

	^ self isMatchedInOneCase
		  ifTrue: [ { self } ]
		  ifFalse: [
				  {
					  (self collect: [ :each | AntlrUnicode lowercaseOf: each ]).
					  (self collect: [ :each | AntlrUnicode uppercaseOf: each ]) } ]
]

{ #category : 'testing' }
AntlrCharacterRange >> isMatchedInOneCase [

	| lower upper |
	lower := self collect: [ :each | AntlrUnicode lowercaseOf: each ].
	upper := self collect: [ :each | AntlrUnicode uppercaseOf: each ].
	^ (lower from = upper from and: [ lower to = upper to ]) or: [
		  self mixesCases or: [ lower to - lower from ~= (upper to - upper from) ] ]
]

{ #category : 'testing' }
AntlrCharacterRange >> mixesCases [
	"Answer whether one end is an uppercase letter and the other one is not."

	^ (AntlrUnicode lowercaseOf: from) = from ~= ((AntlrUnicode lowercaseOf: to) = to)
]

{ #category : 'printing' }
AntlrCharacterRange >> printOn: aStream [

	aStream << (AntlrEscapes literalOf: from).
	from = to ifFalse: [ aStream << '..' << (AntlrEscapes literalOf: to) ]
]

{ #category : 'accessing' }
AntlrCharacterRange >> to [

	^ to
]

{ #category : 'accessing' }
AntlrCharacterRange >> unexpectedCharacters [
	"Answer the characters that somebody who writes [A-z] may not think of."

	(self mixesCases and: [ from <= 127 and: [ to <= 127 ] ]) ifFalse: [ ^ '' ].
	^ String streamContents: [ :stream |
			  from to: to - 1 do: [ :each | each asCharacter isLetter ifFalse: [ stream nextPut: each asCharacter ] ] ]
]
