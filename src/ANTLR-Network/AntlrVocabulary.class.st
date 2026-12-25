"
I give the names of the tokens of a grammar. A token type is a number from 1. A type may have a symbolic name such as ID, a literal such as 'while', or both.

	aVocabulary displayNameAt: 3 ""the literal, else the symbolic name, else 3""

Internal representation
	symbolicNames: a Dictionary from a type to a name
	literalNames: a Dictionary from a type to a literal, quotes included
"
Class {
	#name : 'AntlrVocabulary',
	#superclass : 'Object',
	#instVars : [
		'symbolicNames',
		'literalNames'
	],
	#category : 'ANTLR-Network-Network',
	#package : 'ANTLR-Network',
	#tag : 'Network'
}

{ #category : 'accessing' }
AntlrVocabulary >> displayNameAt: aType [
	"Answer how to name a token type in a message."

	^ (self literalNameAt: aType) ifNil: [ (self symbolicNameAt: aType) ifNil: [ aType printString ] ]
]

{ #category : 'printing' }
AntlrVocabulary >> displayStringForAll: anIntervalSet [
	"Answer the names of token types as a message lists them: one name, or several between braces."

	anIntervalSet isEmpty ifTrue: [ ^ '{}' ].
	^ String streamContents: [ :stream |
			  anIntervalSet size > 1 ifTrue: [ stream nextPut: ${ ].
			  anIntervalSet asArray do: [ :each | stream << (self elementNameAt: each) ] separatedBy: [ stream << ', ' ].
			  anIntervalSet size > 1 ifTrue: [ stream nextPut: $} ] ]
]

{ #category : 'private' }
AntlrVocabulary >> elementNameAt: aType [

	^ aType = -1
		  ifTrue: [ '<EOF>' ]
		  ifFalse: [
				  aType = -2
					  ifTrue: [ '<EPSILON>' ]
					  ifFalse: [ self displayNameAt: aType ] ]
]

{ #category : 'initialization' }
AntlrVocabulary >> initialize [

	super initialize.
	symbolicNames := Dictionary new.
	literalNames := Dictionary new
]

{ #category : 'accessing' }
AntlrVocabulary >> literalNameAt: aType [
	"Answer the literal of a token type, with its quotes, or nil."

	^ literalNames at: aType ifAbsent: [ nil ]
]

{ #category : 'accessing' }
AntlrVocabulary >> literalNames [

	^ literalNames
]

{ #category : 'accessing' }
AntlrVocabulary >> symbolicNameAt: aType [
	"Answer the name of a token type, or nil."

	^ aType = -1
		  ifTrue: [ 'EOF' ]
		  ifFalse: [ symbolicNames at: aType ifAbsent: [ nil ] ]
]

{ #category : 'accessing' }
AntlrVocabulary >> symbolicNames [

	^ symbolicNames
]

{ #category : 'accessing' }
AntlrVocabulary >> typeNamed: aString [
	"Answer the token type of a symbolic name or of a literal with its quotes, or nil."

	aString = 'EOF' ifTrue: [ ^ -1 ].
	^ symbolicNames keyAtValue: aString ifAbsent: [ literalNames keyAtValue: aString ifAbsent: [ nil ] ]
]
