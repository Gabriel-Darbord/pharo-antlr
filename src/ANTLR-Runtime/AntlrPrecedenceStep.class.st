"
I go on only when an operator of this precedence is allowed.
"
Class {
	#name : 'AntlrPrecedenceStep',
	#superclass : 'AntlrElementStep',
	#instVars : [
		'precedence'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrPrecedenceStep >> precedence [

	^ precedence
]

{ #category : 'accessing' }
AntlrPrecedenceStep >> precedence: anObject [

	precedence := anObject
]

{ #category : 'running' }
AntlrPrecedenceStep >> runOn: aParser [

	aParser state: state.
	(aParser allowsPrecedence: precedence) ifFalse: [
			AntlrFailedPredicate new
				parser: aParser text: ('precpred(_ctx, {1})' format: { precedence }) message: nil;
				signal ]
]
