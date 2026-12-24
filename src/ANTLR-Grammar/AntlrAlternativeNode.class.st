"
I am one alternative of a block.

Internal representation
	elements: my elements in order; none when I match nothing
	label: the name after #, an AntlrGrammarToken, or nil
	options: my options, such as assoc
	commands: the commands after -> in a lexer rule
"
Class {
	#name : 'AntlrAlternativeNode',
	#superclass : 'AntlrNode',
	#instVars : [
		'elements',
		'label',
		'options',
		'commands'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrAlternativeNode >> acceptVisitor: aVisitor [

	^ aVisitor visitAlternative: self
]

{ #category : 'accessing' }
AntlrAlternativeNode >> commands [

	^ commands
]

{ #category : 'accessing' }
AntlrAlternativeNode >> commands: anObject [

	commands := anObject
]

{ #category : 'accessing' }
AntlrAlternativeNode >> elements [

	^ elements
]

{ #category : 'accessing' }
AntlrAlternativeNode >> elements: anObject [

	elements := anObject
]

{ #category : 'initialization' }
AntlrAlternativeNode >> initialize [

	super initialize.
	elements := OrderedCollection new.
	options := OrderedDictionary new.
	commands := OrderedCollection new
]

{ #category : 'testing' }
AntlrAlternativeNode >> isSingleSetElementInLexer: aBoolean [
	"Answer whether I match one symbol that can be an element of a set."

	^ commands isEmpty and: [ elements size = 1 and: [ elements first isSetElementInLexer: aBoolean ] ]
]

{ #category : 'accessing' }
AntlrAlternativeNode >> label [

	^ label
]

{ #category : 'accessing' }
AntlrAlternativeNode >> label: anObject [

	label := anObject
]

{ #category : 'accessing' }
AntlrAlternativeNode >> labelName [
	"Answer the name after #, or nil."

	^ label ifNotNil: [ label text ]
]

{ #category : 'accessing' }
AntlrAlternativeNode >> options [

	^ options
]

{ #category : 'accessing' }
AntlrAlternativeNode >> options: anObject [

	options := anObject
]
