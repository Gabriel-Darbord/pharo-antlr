"
I let the parser through when the precedence of the current rule is at most mine. I guard the operators of a left recursive rule.

Internal representation
	precedence: the precedence of the operator behind me
"
Class {
	#name : 'AntlrPrecedenceTransition',
	#superclass : 'AntlrTransition',
	#instVars : [
		'precedence'
	],
	#category : 'ANTLR-Network-Transitions',
	#package : 'ANTLR-Network',
	#tag : 'Transitions'
}

{ #category : 'testing' }
AntlrPrecedenceTransition >> isPredicate [

	^ true
]

{ #category : 'accessing' }
AntlrPrecedenceTransition >> precedence [

	^ precedence
]

{ #category : 'accessing' }
AntlrPrecedenceTransition >> precedence: anObject [

	precedence := anObject
]

{ #category : 'accessing' }
AntlrPrecedenceTransition >> typeCode [

	^ 10
]

{ #category : 'accessing' }
AntlrPrecedenceTransition >> values [

	^ { precedence. 0. 0 }
]
