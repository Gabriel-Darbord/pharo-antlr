"
I tell that a text has errors. When I am resumed, the answer is the tree that the parser made in spite of them.

	[ grammar parse: '1 + + 2' ] on: AntlrParseError do: [ :error | error errors ]
"
Class {
	#name : 'AntlrParseError',
	#superclass : 'Error',
	#instVars : [
		'errors',
		'tree'
	],
	#category : 'ANTLR-Runtime-Errors',
	#package : 'ANTLR-Runtime',
	#tag : 'Errors'
}

{ #category : 'accessing' }
AntlrParseError >> errors [

	^ errors
]

{ #category : 'accessing' }
AntlrParseError >> errors: anObject [

	errors := anObject
]

{ #category : 'testing' }
AntlrParseError >> isResumable [
	"To resume answers the tree that the parser made in spite of the errors."

	^ true
]

{ #category : 'accessing' }
AntlrParseError >> messageText [
	"Each error is a line, with its place and its sentence."

	^ messageText ifNil: [
		  String streamContents: [ :stream | errors ifNotNil: [ errors do: [ :each | stream print: each ] separatedBy: [ stream lf ] ] ] ]
]

{ #category : 'accessing' }
AntlrParseError >> tree [

	^ tree
]

{ #category : 'accessing' }
AntlrParseError >> tree: anObject [

	tree := anObject
]
