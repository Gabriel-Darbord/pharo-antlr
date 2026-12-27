"
I give a name to an element: name=element, or name+=element for a list.

Internal representation
	label: the name, an AntlrGrammarToken
	isList: true for +=
	element: the element I name
"
Class {
	#name : 'AntlrLabelNode',
	#superclass : 'AntlrElementNode',
	#instVars : [
		'label',
		'isList',
		'element'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrLabelNode >> acceptVisitor: aVisitor [

	^ aVisitor visitLabel: self
]

{ #category : 'accessing' }
AntlrLabelNode >> element [

	^ element
]

{ #category : 'accessing' }
AntlrLabelNode >> element: anObject [

	element := anObject
]

{ #category : 'initialization' }
AntlrLabelNode >> initialize [

	super initialize.
	isList := false
]

{ #category : 'testing' }
AntlrLabelNode >> isCallTo: aString [

	^ element isCallTo: aString
]

{ #category : 'accessing' }
AntlrLabelNode >> isList [

	^ isList
]

{ #category : 'accessing' }
AntlrLabelNode >> isList: anObject [

	isList := anObject
]

{ #category : 'accessing' }
AntlrLabelNode >> label [

	^ label
]

{ #category : 'accessing' }
AntlrLabelNode >> label: anObject [

	label := anObject
]

{ #category : 'accessing' }
AntlrLabelNode >> labelToken [

	^ label
]

{ #category : 'testing' }
AntlrLabelNode >> namesTheSameAs: aLabel [
	"Answer whether the two labels can be one field of a tree node."

	^ isList = aLabel isList and: [ element ruleName = aLabel element ruleName ]
]

{ #category : 'accessing' }
AntlrLabelNode >> unlabeled [

	^ element
]
