"
I let the parser or the lexer through when a predicate of the grammar answers true.

Internal representation
	ruleIndex: the index of the rule that holds the predicate
	predicateIndex: the index of the predicate, counted in the whole grammar
	isContextDependent: true when the predicate reads an attribute of its rule
"
Class {
	#name : 'AntlrPredicateTransition',
	#superclass : 'AntlrTransition',
	#instVars : [
		'ruleIndex',
		'predicateIndex',
		'isContextDependent'
	],
	#category : 'ANTLR-Network-Transitions',
	#package : 'ANTLR-Network',
	#tag : 'Transitions'
}

{ #category : 'accessing' }
AntlrPredicateTransition >> isContextDependent [

	^ isContextDependent
]

{ #category : 'accessing' }
AntlrPredicateTransition >> isContextDependent: anObject [

	isContextDependent := anObject
]

{ #category : 'testing' }
AntlrPredicateTransition >> isPredicate [

	^ true
]

{ #category : 'accessing' }
AntlrPredicateTransition >> predicateIndex [

	^ predicateIndex
]

{ #category : 'accessing' }
AntlrPredicateTransition >> predicateIndex: anObject [

	predicateIndex := anObject
]

{ #category : 'accessing' }
AntlrPredicateTransition >> ruleIndex [

	^ ruleIndex
]

{ #category : 'accessing' }
AntlrPredicateTransition >> ruleIndex: anObject [

	ruleIndex := anObject
]

{ #category : 'accessing' }
AntlrPredicateTransition >> typeCode [

	^ 4
]

{ #category : 'accessing' }
AntlrPredicateTransition >> values [

	^ { ruleIndex. predicateIndex. (isContextDependent ifTrue: [ 1 ] ifFalse: [ 0 ]) }
]
