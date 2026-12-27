"
I end a rule at a token that it cannot read. The rule catches me, reports the error, and looks for a place to go on.

Internal representation
	parser: the parser
	token: the token
	context: the node of the rule
"
Class {
	#name : 'AntlrRecognitionError',
	#superclass : 'Error',
	#instVars : [
		'parser',
		'token',
		'context'
	],
	#category : 'ANTLR-Runtime-Errors',
	#package : 'ANTLR-Runtime',
	#tag : 'Errors'
}

{ #category : 'accessing' }
AntlrRecognitionError >> context [

	^ context
]

{ #category : 'private' }
AntlrRecognitionError >> describe [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
AntlrRecognitionError >> messageText [
	"Answer the sentence of ANTLR."

	^ messageText ifNil: [ messageText := self describe ]
]

{ #category : 'accessing' }
AntlrRecognitionError >> parser [

	^ parser
]

{ #category : 'initialization' }
AntlrRecognitionError >> parser: aParser [
	"The next token of the parser is the one that does not fit."

	parser := aParser.
	token := aParser tokens next.
	context := aParser context
]

{ #category : 'accessing' }
AntlrRecognitionError >> token [

	^ token
]

{ #category : 'accessing' }
AntlrRecognitionError >> token: anObject [

	token := anObject
]
