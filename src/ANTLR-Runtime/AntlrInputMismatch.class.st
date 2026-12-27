"
I am signaled at a token that is not the expected one.

Internal representation
	state: the number of the network state
"
Class {
	#name : 'AntlrInputMismatch',
	#superclass : 'AntlrRecognitionError',
	#instVars : [
		'state'
	],
	#category : 'ANTLR-Runtime-Errors',
	#package : 'ANTLR-Runtime',
	#tag : 'Errors'
}

{ #category : 'private' }
AntlrInputMismatch >> describe [

	^ String streamContents: [ :stream |
			  stream << 'mismatched input '.
			  parser printToken: token on: stream.
			  stream << ' expecting ' << (parser vocabulary displayStringForAll: (parser expectedAt: state in: context)) ]
]

{ #category : 'initialization' }
AntlrInputMismatch >> parser: aParser [

	super parser: aParser.
	state := aParser state
]

{ #category : 'initialization' }
AntlrInputMismatch >> parser: aParser state: aStateNumber context: aRuleTree [
	"The parser could have ended the rule before the token, so the mistake is seen from an earlier state."

	self parser: aParser.
	state := aStateNumber.
	context := aRuleTree
]

{ #category : 'accessing' }
AntlrInputMismatch >> state [

	^ state
]

{ #category : 'accessing' }
AntlrInputMismatch >> state: anObject [

	state := anObject
]
