"
I am a leaf of the tree: a token that the parser matched.
"
Class {
	#name : 'AntlrTokenTree',
	#superclass : 'AntlrParseTree',
	#instVars : [
		'token'
	],
	#category : 'ANTLR-Runtime-Trees',
	#package : 'ANTLR-Runtime',
	#tag : 'Trees'
}

{ #category : 'visiting' }
AntlrTokenTree >> acceptVisitor: aVisitor [

	^ aVisitor visitToken: self
]

{ #category : 'testing' }
AntlrTokenTree >> isToken [

	^ true
]

{ #category : 'enumerating' }
AntlrTokenTree >> leavesDo: aBlock [

	aBlock value: self
]

{ #category : 'printing' }
AntlrTokenTree >> printTreeOn: aStream [

	aStream << (AntlrToken visibleFormOf: token text)
]

{ #category : 'accessing' }
AntlrTokenTree >> start [

	^ token
]

{ #category : 'accessing' }
AntlrTokenTree >> stop [

	^ token
]

{ #category : 'visiting' }
AntlrTokenTree >> tellListener: aListener [

	aListener visitToken: self
]

{ #category : 'accessing' }
AntlrTokenTree >> text [

	^ token text
]

{ #category : 'accessing' }
AntlrTokenTree >> token [

	^ token
]

{ #category : 'accessing' }
AntlrTokenTree >> token: anObject [

	token := anObject
]

{ #category : 'accessing' }
AntlrTokenTree >> type [

	^ token type
]
