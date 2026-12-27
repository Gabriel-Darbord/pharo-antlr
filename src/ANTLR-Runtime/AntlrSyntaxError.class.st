"
I say what is wrong at one place of a source. The sentence is the one of ANTLR.

Internal representation
	line: the line, from 1
	column: the number of characters before the place in this line
	messageText: the sentence
	offender: the token where the parser saw the error, or nil when the lexer did
	recognizer: the lexer or the parser
"
Class {
	#name : 'AntlrSyntaxError',
	#superclass : 'Object',
	#instVars : [
		'line',
		'column',
		'messageText',
		'offender',
		'recognizer'
	],
	#category : 'ANTLR-Runtime-Lexing',
	#package : 'ANTLR-Runtime',
	#tag : 'Lexing'
}

{ #category : 'accessing' }
AntlrSyntaxError >> column [

	^ column
]

{ #category : 'accessing' }
AntlrSyntaxError >> column: anObject [

	column := anObject
]

{ #category : 'accessing' }
AntlrSyntaxError >> line [

	^ line
]

{ #category : 'accessing' }
AntlrSyntaxError >> line: anObject [

	line := anObject
]

{ #category : 'accessing' }
AntlrSyntaxError >> messageText [

	^ messageText
]

{ #category : 'accessing' }
AntlrSyntaxError >> messageText: anObject [

	messageText := anObject
]

{ #category : 'accessing' }
AntlrSyntaxError >> offender [

	^ offender
]

{ #category : 'accessing' }
AntlrSyntaxError >> offender: anObject [

	offender := anObject
]

{ #category : 'printing' }
AntlrSyntaxError >> printOn: aStream [

	aStream
		<< 'line ';
		print: line;
		<< ':';
		print: column;
		space;
		<< messageText
]

{ #category : 'accessing' }
AntlrSyntaxError >> recognizer [

	^ recognizer
]

{ #category : 'accessing' }
AntlrSyntaxError >> recognizer: anObject [

	recognizer := anObject
]
