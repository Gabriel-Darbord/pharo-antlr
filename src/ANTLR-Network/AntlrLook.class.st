"
I hold the tokens that can come next in a network. I also tell whether a predicate decides on some of them, and whether the end can be reached without a token.
"
Class {
	#name : 'AntlrLook',
	#superclass : 'Object',
	#instVars : [
		'tokens',
		'hitsPredicate',
		'reachesEnd'
	],
	#category : 'ANTLR-Network-Looking',
	#package : 'ANTLR-Network',
	#tag : 'Looking'
}

{ #category : 'adding' }
AntlrLook >> addFirst: aLook [
	"Add what a called rule can begin with."

	tokens addAll: aLook tokens.
	hitsPredicate := hitsPredicate or: [ aLook hitsPredicate ]
]

{ #category : 'accessing' }
AntlrLook >> hitsPredicate [

	^ hitsPredicate
]

{ #category : 'accessing' }
AntlrLook >> hitsPredicate: anObject [

	hitsPredicate := anObject
]

{ #category : 'initialization' }
AntlrLook >> initialize [

	super initialize.
	tokens := AntlrIntervalSet new.
	hitsPredicate := false.
	reachesEnd := false
]

{ #category : 'testing' }
AntlrLook >> isDecisive [
	"Answer whether the next token alone tells that this is the way to go."

	^ hitsPredicate not and: [ tokens isNotEmpty ]
]

{ #category : 'accessing' }
AntlrLook >> reachesEnd [

	^ reachesEnd
]

{ #category : 'accessing' }
AntlrLook >> reachesEnd: anObject [

	reachesEnd := anObject
]

{ #category : 'accessing' }
AntlrLook >> tokens [

	^ tokens
]

{ #category : 'accessing' }
AntlrLook >> tokens: anObject [

	tokens := anObject
]
