"
I am a block of alternatives: the body of a rule, or a group between parentheses.

Internal representation
	alternatives: my alternatives, AntlrAlternativeNode
"
Class {
	#name : 'AntlrBlockNode',
	#superclass : 'AntlrElementNode',
	#instVars : [
		'alternatives'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrBlockNode >> acceptVisitor: aVisitor [

	^ aVisitor visitBlock: self
]

{ #category : 'adding' }
AntlrBlockNode >> addAlternativeWith: anElement [

	| alternative |
	alternative := AntlrAlternativeNode new.
	alternative token: token.
	alternative elements add: anElement.
	alternatives add: alternative
]

{ #category : 'accessing' }
AntlrBlockNode >> alternatives [

	^ alternatives
]

{ #category : 'accessing' }
AntlrBlockNode >> alternatives: anObject [

	alternatives := anObject
]

{ #category : 'converting' }
AntlrBlockNode >> asBlockFrom: aToken [

	^ self
]

{ #category : 'converting' }
AntlrBlockNode >> asSet [

	^ AntlrSetNode new
		  token: token;
		  elements: (alternatives collect: [ :each | each elements first ]);
		  yourself
]

{ #category : 'converting' }
AntlrBlockNode >> asSetInLexer: aBoolean [

	^ (self isSetInLexer: aBoolean)
		  ifTrue: [ self asSet ]
		  ifFalse: [ self ]
]

{ #category : 'testing' }
AntlrBlockNode >> canHaveLabel [

	^ false
]

{ #category : 'testing' }
AntlrBlockNode >> hasWildcardAlternative [

	^ alternatives anySatisfy: [ :each | each elements size = 1 and: [ each elements first isWildcard ] ]
]

{ #category : 'initialization' }
AntlrBlockNode >> initialize [

	super initialize.
	alternatives := OrderedCollection new
]

{ #category : 'testing' }
AntlrBlockNode >> isSetInLexer: aBoolean [
	"Answer whether every alternative matches one symbol, so that one set can replace the block."

	^ alternatives size > 1 and: [
		  options isEmpty and: [ alternatives allSatisfy: [ :each | each isSingleSetElementInLexer: aBoolean ] ] ]
]
