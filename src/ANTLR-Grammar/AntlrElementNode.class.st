"
I am an element of an alternative.

Internal representation
	options: the options between < and >
	state: the state of the network where I begin, known when the network is built
"
Class {
	#name : 'AntlrElementNode',
	#superclass : 'AntlrNode',
	#instVars : [
		'options',
		'state'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
AntlrElementNode >> aliasLiteral [
	"Answer the text of a literal without options, or nil."

	^ nil
]

{ #category : 'converting' }
AntlrElementNode >> asBlockFrom: aToken [
	"Answer a block with me as its only element."

	^ AntlrBlockNode new
		  token: aToken;
		  addAlternativeWith: self;
		  yourself
]

{ #category : 'converting' }
AntlrElementNode >> asSetInLexer: aBoolean [
	"Answer a set that matches the same as I do, or myself."

	^ self
]

{ #category : 'testing' }
AntlrElementNode >> canHaveLabel [

	^ true
]

{ #category : 'initialization' }
AntlrElementNode >> initialize [

	super initialize.
	options := OrderedDictionary new
]

{ #category : 'testing' }
AntlrElementNode >> isCallByNameTo: aString [

	^ false
]

{ #category : 'testing' }
AntlrElementNode >> isCallTo: aString [
	"Answer whether I am a call to the rule, with a label or not. A call with arguments does not count."

	^ false
]

{ #category : 'testing' }
AntlrElementNode >> isEmptyMatch [
	"Answer whether I am code, which consumes nothing."

	^ false
]

{ #category : 'testing' }
AntlrElementNode >> isList [

	^ false
]

{ #category : 'testing' }
AntlrElementNode >> isLiteral [

	^ false
]

{ #category : 'testing' }
AntlrElementNode >> isSetElementInLexer: aBoolean [

	^ false
]

{ #category : 'testing' }
AntlrElementNode >> isWildcard [

	^ false
]

{ #category : 'accessing' }
AntlrElementNode >> labelToken [
	"Answer the token of my label, or nil."

	^ nil
]

{ #category : 'accessing' }
AntlrElementNode >> options [

	^ options
]

{ #category : 'accessing' }
AntlrElementNode >> options: anObject [

	options := anObject
]

{ #category : 'accessing' }
AntlrElementNode >> ruleName [
	"Answer the name of the parser rule I call, or nil."

	^ nil
]

{ #category : 'accessing' }
AntlrElementNode >> state [

	^ state
]

{ #category : 'accessing' }
AntlrElementNode >> state: anObject [

	state := anObject
]

{ #category : 'accessing' }
AntlrElementNode >> unlabeled [

	^ self
]
