"
I am true when one of my operands is.
"
Class {
	#name : 'AntlrAnyCondition',
	#superclass : 'AntlrCompositeCondition',
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'instance creation' }
AntlrAnyCondition class >> decisiveOf: precedences [

	^ precedences max
]

{ #category : 'combining' }
AntlrAnyCondition >> afterPrecedenceOf: aParser [

	| rest |
	rest := operands collect: [ :each | each afterPrecedenceOf: aParser ] thenReject: [ :each | each isNil ].
	rest ifEmpty: [ ^ nil ].
	^ rest fold: [ :one :other | one or: other ]
]

{ #category : 'testing' }
AntlrAnyCondition >> holdsFor: aParser in: aNode [

	^ operands anySatisfy: [ :each | each holdsFor: aParser in: aNode ]
]

{ #category : 'printing' }
AntlrAnyCondition >> operator [

	^ '||'
]
