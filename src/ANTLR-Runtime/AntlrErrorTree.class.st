"
I am a token that is in the tree because of an error. Either the parser did not expect it, or it was missing and the parser made it up.
"
Class {
	#name : 'AntlrErrorTree',
	#superclass : 'AntlrTokenTree',
	#category : 'ANTLR-Runtime-Trees',
	#package : 'ANTLR-Runtime',
	#tag : 'Trees'
}

{ #category : 'visiting' }
AntlrErrorTree >> acceptVisitor: aVisitor [

	^ aVisitor visitError: self
]

{ #category : 'testing' }
AntlrErrorTree >> isError [

	^ true
]

{ #category : 'testing' }
AntlrErrorTree >> isMissing [
	"Answer whether my token is not in the source."

	^ token index = 0
]

{ #category : 'visiting' }
AntlrErrorTree >> tellListener: aListener [

	aListener visitError: self
]
