"
I am an error or a warning about a grammar, with its place.

	aProblem printString ""error(56): Expr.g4:3:12: rule foo is not defined""

Internal representation
	code: the number the ANTLR tool gives to the same problem
	isWarning: true when the grammar can still be used
	messageText: a sentence that says what is wrong
	sourceName: the file
	line: the line, from 1, or nil when the problem has no place
	column: the column, from 0
"
Class {
	#name : 'AntlrProblem',
	#superclass : 'Object',
	#instVars : [
		'code',
		'isWarning',
		'messageText',
		'sourceName',
		'line',
		'column'
	],
	#category : 'ANTLR-Grammar-Reading',
	#package : 'ANTLR-Grammar',
	#tag : 'Reading'
}

{ #category : 'comparing' }
AntlrProblem >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self species = anObject species ifFalse: [ ^ false ].
	^ code = anObject code and: [ line = anObject line and: [ column = anObject column and: [ messageText = anObject messageText and: [ sourceName = anObject sourceName ] ] ] ]
]

{ #category : 'accessing' }
AntlrProblem >> code [

	^ code
]

{ #category : 'accessing' }
AntlrProblem >> code: anObject [

	code := anObject
]

{ #category : 'accessing' }
AntlrProblem >> column [

	^ column
]

{ #category : 'accessing' }
AntlrProblem >> column: anObject [

	column := anObject
]

{ #category : 'comparing' }
AntlrProblem >> hash [

	^ (code hash bitXor: line hash) bitXor: messageText hash
]

{ #category : 'accessing' }
AntlrProblem >> isWarning [

	^ isWarning
]

{ #category : 'accessing' }
AntlrProblem >> isWarning: anObject [

	isWarning := anObject
]

{ #category : 'accessing' }
AntlrProblem >> line [

	^ line
]

{ #category : 'accessing' }
AntlrProblem >> line: anObject [

	line := anObject
]

{ #category : 'accessing' }
AntlrProblem >> messageText [

	^ messageText
]

{ #category : 'accessing' }
AntlrProblem >> messageText: anObject [

	messageText := anObject
]

{ #category : 'printing' }
AntlrProblem >> printOn: aStream [
	"A problem without a code is one that the ANTLR tool does not have."

	aStream << (isWarning
		 ifTrue: [ 'warning' ]
		 ifFalse: [ 'error' ]).
	code ifNotNil: [
			aStream
				<< '(';
				print: code;
				<< ')' ].
	aStream << ': '.
	line ifNotNil: [
			sourceName ifNotNil: [ aStream << sourceName << ':' ].
			aStream
				print: line;
				<< ':';
				print: column;
				<< ': ' ].
	aStream << messageText
]

{ #category : 'accessing' }
AntlrProblem >> sourceName [

	^ sourceName
]

{ #category : 'accessing' }
AntlrProblem >> sourceName: anObject [

	sourceName := anObject
]
