"
I am a predicate that the grammar has as code. A block stands for it.

Internal representation
	predicateIndex: the number of the predicate in the grammar, from 0
	isContextDependent: whether the predicate needs the node of its rule
"
Class {
	#name : 'AntlrPredicateCondition',
	#superclass : 'AntlrCondition',
	#instVars : [
		'predicateIndex',
		'isContextDependent'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'comparing' }
AntlrPredicateCondition >> = anObject [

	^ self class = anObject class and: [ predicateIndex = anObject predicateIndex ]
]

{ #category : 'comparing' }
AntlrPredicateCondition >> hash [

	^ self class hash bitXor: predicateIndex
]

{ #category : 'testing' }
AntlrPredicateCondition >> holdsFor: aParser in: aNode [

	^ aParser testPredicate: predicateIndex in: (isContextDependent ifTrue: [ aNode ])
]

{ #category : 'initialization' }
AntlrPredicateCondition >> initialize [

	super initialize.
	isContextDependent := false
]

{ #category : 'accessing' }
AntlrPredicateCondition >> isContextDependent [

	^ isContextDependent
]

{ #category : 'accessing' }
AntlrPredicateCondition >> isContextDependent: anObject [

	isContextDependent := anObject
]

{ #category : 'accessing' }
AntlrPredicateCondition >> predicateIndex [

	^ predicateIndex
]

{ #category : 'accessing' }
AntlrPredicateCondition >> predicateIndex: anObject [

	predicateIndex := anObject
]

{ #category : 'printing' }
AntlrPredicateCondition >> printOn: aStream [

	aStream
		<< '{';
		print: predicateIndex;
		<< '}?'
]
