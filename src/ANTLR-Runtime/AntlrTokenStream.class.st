"
I give a parser its tokens. I ask the lexer for them when they are needed. The parser only sees the tokens of the channel 0, but I keep all of them.

Internal representation
	lexer: cuts the source into tokens
	all: the tokens that were read
	visible: those of them that the parser sees
	types: the types of the visible tokens
	size: the number of visible tokens
	position: the place of the next token among the visible ones, from 1
"
Class {
	#name : 'AntlrTokenStream',
	#superclass : 'Object',
	#instVars : [
		'lexer',
		'all',
		'visible',
		'types',
		'size',
		'position'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'reading' }
AntlrTokenStream >> advance [
	"The token after this one is read from the source at once, so the errors of the lexer come before those of the parser there."

	position := position + 1.
	self visibleAt: position
]

{ #category : 'accessing' }
AntlrTokenStream >> all [

	^ all
]

{ #category : 'initialization' }
AntlrTokenStream >> initialize [

	super initialize.
	all := OrderedCollection new.
	visible := OrderedCollection new.
	types := Array new: 64.
	size := 0.
	position := 1
]

{ #category : 'accessing' }
AntlrTokenStream >> lexer [

	^ lexer
]

{ #category : 'accessing' }
AntlrTokenStream >> lexer: anObject [

	lexer := anObject
]

{ #category : 'accessing' }
AntlrTokenStream >> next [
	"Answer the next token and stay in front of it."

	^ self visibleAt: position
]

{ #category : 'accessing' }
AntlrTokenStream >> nextType [

	^ self typeAt: position
]

{ #category : 'accessing' }
AntlrTokenStream >> position [

	^ position
]

{ #category : 'accessing' }
AntlrTokenStream >> position: anObject [

	position := anObject
]

{ #category : 'accessing' }
AntlrTokenStream >> previous [
	"Answer the token that was read last, or nil."

	^ position > 1 ifTrue: [ visible at: position - 1 ]
]

{ #category : 'private' }
AntlrTokenStream >> readVisible [

	| token |
	[
		token := lexer nextToken.
		all addLast: token.
		token channel = 0 or: [ token isEnd ] ] whileFalse.
	visible addLast: token.
	size := size + 1.
	size > types size ifTrue: [ types := types , (Array new: types size) ].
	types at: size put: token type
]

{ #category : 'accessing' }
AntlrTokenStream >> size [

	^ size
]

{ #category : 'accessing' }
AntlrTokenStream >> textFrom: aToken to: anotherToken [
	"Answer the text of all the tokens between the two, hidden ones too."

	^ String streamContents: [ :stream |
			  (aToken index max: 1) to: (anotherToken index min: all size) do: [ :index |
					  | token |
					  token := all at: index.
					  token isEnd ifTrue: [ ^ stream contents ].
					  stream << token text ] ]
]

{ #category : 'accessing' }
AntlrTokenStream >> typeAt: aPlace [
	"Answer the type of a visible token. All places after the end have the type of the end."

	^ aPlace <= size
		  ifTrue: [ types at: aPlace ]
		  ifFalse: [ (self visibleAt: aPlace) type ]
]

{ #category : 'accessing' }
AntlrTokenStream >> types [

	^ types
]

{ #category : 'accessing' }
AntlrTokenStream >> visible [

	^ visible
]

{ #category : 'accessing' }
AntlrTokenStream >> visibleAt: aPlace [

	[ aPlace <= size ] whileFalse: [
			(size > 0 and: [ visible last isEnd ]) ifTrue: [ ^ visible last ].
			self readVisible ].
	^ visible at: aPlace
]
