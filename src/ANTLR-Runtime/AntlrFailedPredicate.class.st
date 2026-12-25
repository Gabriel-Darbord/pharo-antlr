"
I am signaled when a predicate is false and there is no other way.
"
Class {
	#name : 'AntlrFailedPredicate',
	#superclass : 'AntlrRecognitionError',
	#instVars : [
		'reason'
	],
	#category : 'ANTLR-Runtime-Errors',
	#package : 'ANTLR-Runtime',
	#tag : 'Errors'
}

{ #category : 'describing' }
AntlrFailedPredicate >> describe [

	^ 'rule {1} {2}' format: {
			  context ruleName.
			  reason }
]

{ #category : 'initialization' }
AntlrFailedPredicate >> parser: aParser text: aString message: aMessage [
	"aMessage is the one that the grammar gives, or nil. aString is the code of the predicate."

	self parser: aParser.
	reason := aMessage ifNil: [ 'failed predicate: \{{1}\}?' format: { aString } ]
]
