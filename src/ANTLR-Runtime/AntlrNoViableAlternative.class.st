"
I am signaled when no alternative goes with the next tokens.

Internal representation
	startToken: the token where the decision began. My token is the first one that did not fit.
"
Class {
	#name : 'AntlrNoViableAlternative',
	#superclass : 'AntlrRecognitionError',
	#instVars : [
		'startToken'
	],
	#category : 'ANTLR-Runtime-Errors',
	#package : 'ANTLR-Runtime',
	#tag : 'Errors'
}

{ #category : 'private' }
AntlrNoViableAlternative >> describe [

	| text |
	text := startToken isEnd
		        ifTrue: [ '<EOF>' ]
		        ifFalse: [ parser tokens textFrom: startToken to: token ].
	^ 'no viable alternative at input ''{1}''' format: { (AntlrToken visibleFormOf: text) }
]

{ #category : 'initialization' }
AntlrNoViableAlternative >> parser: aParser [

	super parser: aParser.
	startToken := token
]

{ #category : 'initialization' }
AntlrNoViableAlternative >> parser: aParser startToken: aToken token: anotherToken [

	self parser: aParser.
	startToken := aToken.
	token := anotherToken
]

{ #category : 'accessing' }
AntlrNoViableAlternative >> startToken [

	^ startToken
]
