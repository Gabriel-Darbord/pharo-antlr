"
I am a condition between braces followed by a question mark. The option fail gives the message to report when I answer false.
"
Class {
	#name : 'AntlrPredicateNode',
	#superclass : 'AntlrActionNode',
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrPredicateNode >> acceptVisitor: aVisitor [

	^ aVisitor visitPredicate: self
]

{ #category : 'accessing' }
AntlrPredicateNode >> failCode [
	"Answer the token of the option fail if it is code, or nil."

	^ options at: 'fail' ifPresent: [ :token | token type = #action ifTrue: [ token ] ] ifAbsent: [ nil ]
]

{ #category : 'accessing' }
AntlrPredicateNode >> failMessage [
	"Answer the text of the option fail, or nil when there is none or when it is code."

	^ options
		  at: 'fail'
		  ifPresent: [ :token |
			  token type = #string ifTrue: [
				  String withAll: ((AntlrEscapes codePointsOf: token text) collect: [ :each | each asCharacter ]) ] ]
		  ifAbsent: [ nil ]
]

{ #category : 'testing' }
AntlrPredicateNode >> isContextDependent [
	"Answer whether the code refers to an attribute such as $x, so that it needs the context of its rule."

	^ (1 to: text size - 1) anySatisfy: [ :each | (text at: each) = $$ and: [ (text at: each + 1) isLetter or: [ (text at: each + 1) = $_ ] ] ]
]
