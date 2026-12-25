"
I am signalled when a grammar cannot be used. My message lists each error with its line and its column.

	[ AntlrGrammar fromString: 'grammar G; a : b ;' ]
		on: AntlrGrammarError
		do: [ :error | error problems ]

Internal representation
	problems: the errors and the warnings, a collection of AntlrProblem
"
Class {
	#name : 'AntlrGrammarError',
	#superclass : 'Error',
	#instVars : [
		'problems'
	],
	#category : 'ANTLR-Grammar-Reading',
	#package : 'ANTLR-Grammar',
	#tag : 'Reading'
}

{ #category : 'accessing' }
AntlrGrammarError >> messageText [

	^ messageText ifNil: [
			  String streamContents: [ :stream |
				  (problems reject: [ :each | each isWarning ]) do: [ :each | stream print: each ] separatedBy: [ stream lf ] ] ]
]

{ #category : 'accessing' }
AntlrGrammarError >> problems [

	^ problems
]

{ #category : 'accessing' }
AntlrGrammarError >> problems: anObject [

	problems := anObject
]
