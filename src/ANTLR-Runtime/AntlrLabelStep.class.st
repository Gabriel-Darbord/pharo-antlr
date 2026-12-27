"
I give the answer of a step to a label.
"
Class {
	#name : 'AntlrLabelStep',
	#superclass : 'AntlrStep',
	#instVars : [
		'name',
		'isList',
		'step'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrLabelStep >> isList [

	^ isList
]

{ #category : 'accessing' }
AntlrLabelStep >> isList: anObject [

	isList := anObject
]

{ #category : 'accessing' }
AntlrLabelStep >> name [

	^ name
]

{ #category : 'accessing' }
AntlrLabelStep >> name: anObject [

	name := anObject
]

{ #category : 'running' }
AntlrLabelStep >> runOn: aParser [

	| value |
	value := step runOn: aParser.
	isList
		ifTrue: [ aParser context at: name add: value ]
		ifFalse: [ aParser context at: name put: value ]
]

{ #category : 'accessing' }
AntlrLabelStep >> step [

	^ step
]

{ #category : 'accessing' }
AntlrLabelStep >> step: anObject [

	step := anObject
]
