"
I am true when the operators of a left-recursive rule that are being read bind no stronger than my precedence.
"
Class {
	#name : 'AntlrPrecedenceCondition',
	#superclass : 'AntlrCondition',
	#instVars : [
		'precedence'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'instance creation' }
AntlrPrecedenceCondition class >> precedence: anInteger [

	^ self new
		  precedence: anInteger;
		  yourself
]

{ #category : 'comparing' }
AntlrPrecedenceCondition >> = anObject [

	^ self class = anObject class and: [ precedence = anObject precedence ]
]

{ #category : 'combining' }
AntlrPrecedenceCondition >> afterPrecedenceOf: aParser [

	^ (aParser allowsPrecedence: precedence) ifTrue: [ AntlrNoCondition new ]
]

{ #category : 'comparing' }
AntlrPrecedenceCondition >> hash [

	^ self class hash bitXor: precedence
]

{ #category : 'testing' }
AntlrPrecedenceCondition >> holdsFor: aParser in: aNode [

	^ aParser allowsPrecedence: precedence
]

{ #category : 'testing' }
AntlrPrecedenceCondition >> isPrecedence [

	^ true
]

{ #category : 'accessing' }
AntlrPrecedenceCondition >> precedence [

	^ precedence
]

{ #category : 'accessing' }
AntlrPrecedenceCondition >> precedence: anObject [

	precedence := anObject
]

{ #category : 'printing' }
AntlrPrecedenceCondition >> printOn: aStream [

	aStream
		<< '{';
		print: precedence;
		<< '>=prec}?'
]
