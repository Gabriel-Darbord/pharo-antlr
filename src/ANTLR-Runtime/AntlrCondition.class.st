"
I am what must be true for an alternative to be possible: a predicate of the grammar, a precedence, or a combination of them. A prediction collects me on its way through the network. It asks me only when the tokens do not decide.

	(AntlrPrecedenceCondition precedence: 2) and: (AntlrPredicateCondition new predicateIndex: 0; yourself)

Internal representation
	number: my number among the conditions of a parser, or nil
"
Class {
	#name : 'AntlrCondition',
	#superclass : 'Object',
	#instVars : [
		'number'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'combining' }
AntlrCondition >> afterPrecedenceOf: aParser [
	"Answer what is left of me when my precedences are known, or nil when they make me false."

	^ self
]

{ #category : 'combining' }
AntlrCondition >> and: aCondition [

	aCondition isNone ifTrue: [ ^ self ].
	^ AntlrAllCondition joining: self with: aCondition
]

{ #category : 'testing' }
AntlrCondition >> holdsFor: aParser in: aNode [
	"aNode is the node of the rule that has the decision."

	^ self subclassResponsibility
]

{ #category : 'testing' }
AntlrCondition >> isNone [
	"Answer whether I am always true."

	^ false
]

{ #category : 'testing' }
AntlrCondition >> isPrecedence [

	^ false
]

{ #category : 'accessing' }
AntlrCondition >> number [

	^ number
]

{ #category : 'accessing' }
AntlrCondition >> number: anObject [

	number := anObject
]

{ #category : 'combining' }
AntlrCondition >> operandsFor: aClass [
	"Answer the parts that I bring to a new combination of aClass."

	^ { self }
]

{ #category : 'combining' }
AntlrCondition >> or: aCondition [

	aCondition isNone ifTrue: [ ^ aCondition ].
	^ AntlrAnyCondition joining: self with: aCondition
]
