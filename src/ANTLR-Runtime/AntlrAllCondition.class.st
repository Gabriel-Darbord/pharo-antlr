"
I am true when all my operands are.
"
Class {
	#name : 'AntlrAllCondition',
	#superclass : 'AntlrCompositeCondition',
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'instance creation' }
AntlrAllCondition class >> decisiveOf: precedences [

	^ precedences min
]

{ #category : 'combining' }
AntlrAllCondition >> afterPrecedenceOf: aParser [

	| rest |
	rest := operands collect: [ :each | (each afterPrecedenceOf: aParser) ifNil: [ ^ nil ] ].
	^ rest fold: [ :one :other | one and: other ]
]

{ #category : 'testing' }
AntlrAllCondition >> holdsFor: aParser in: aNode [

	^ operands allSatisfy: [ :each | each holdsFor: aParser in: aNode ]
]

{ #category : 'printing' }
AntlrAllCondition >> operator [

	^ '&&'
]
