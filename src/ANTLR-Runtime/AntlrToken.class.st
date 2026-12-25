"
I am a token: a piece of the source that a lexer has recognized.

	aToken text.
	aToken start. ""the place of my first character in the source""
	aToken stop

An empty token, such as the one at the end of the source, stops before it starts.

Internal representation
	source: the whole text that was read
	type: my number in the vocabulary of the grammar, or -1 at the end of the source
	channel: 0 for the tokens that the parser sees
	start, stop: the places of my first and of my last character
	line: the line I begin in, from 1
	column: the number of characters before me in this line
	index: my place among all the tokens, from 1
	text: the text that an action gave me, else nil
"
Class {
	#name : 'AntlrToken',
	#superclass : 'Object',
	#instVars : [
		'source',
		'type',
		'channel',
		'start',
		'stop',
		'line',
		'column',
		'index',
		'text'
	],
	#category : 'ANTLR-Runtime-Lexing',
	#package : 'ANTLR-Runtime',
	#tag : 'Lexing'
}

{ #category : 'printing' }
AntlrToken class >> visibleFormOf: aString [
	"Answer aString with \n, \r and \t for these characters, as the messages of ANTLR show it."

	^ String streamContents: [ :stream |
			  aString do: [ :each |
					  each
						  caseOf: {
								  ([ Character lf ] -> [ stream << '\n' ]).
								  ([ Character cr ] -> [ stream << '\r' ]).
								  ([ Character tab ] -> [ stream << '\t' ]) }
						  otherwise: [ stream nextPut: each ] ] ]
]

{ #category : 'accessing' }
AntlrToken >> channel [

	^ channel
]

{ #category : 'accessing' }
AntlrToken >> channel: anObject [

	channel := anObject
]

{ #category : 'accessing' }
AntlrToken >> column [

	^ column
]

{ #category : 'accessing' }
AntlrToken >> column: anObject [

	column := anObject
]

{ #category : 'accessing' }
AntlrToken >> index [

	^ index
]

{ #category : 'accessing' }
AntlrToken >> index: anObject [

	index := anObject
]

{ #category : 'testing' }
AntlrToken >> isEnd [
	"Answer whether I stand for the end of the source."

	^ type = -1
]

{ #category : 'accessing' }
AntlrToken >> line [

	^ line
]

{ #category : 'accessing' }
AntlrToken >> line: anObject [

	line := anObject
]

{ #category : 'printing' }
AntlrToken >> printOn: aStream [
	"As ANTLR prints a token. There the places and the index count from 0."

	self printOn: aStream typeName: type asString
]

{ #category : 'printing' }
AntlrToken >> printOn: aStream typeName: aString [

	aStream
		<< '[@';
		print: index - 1;
		<< ',';
		print: start - 1;
		<< ':';
		print: stop - 1;
		<< '=''';
		<< (self class visibleFormOf: self text);
		<< ''',<';
		<< aString;
		<< '>'.
	channel > 0 ifTrue: [ aStream << ',channel='; print: channel ].
	aStream
		<< ',';
		print: line;
		<< ':';
		print: column;
		<< ']'
]

{ #category : 'accessing' }
AntlrToken >> source [

	^ source
]

{ #category : 'accessing' }
AntlrToken >> source: anObject [

	source := anObject
]

{ #category : 'accessing' }
AntlrToken >> start [

	^ start
]

{ #category : 'accessing' }
AntlrToken >> start: anObject [

	start := anObject
]

{ #category : 'accessing' }
AntlrToken >> stop [

	^ stop
]

{ #category : 'accessing' }
AntlrToken >> stop: anObject [

	stop := anObject
]

{ #category : 'accessing' }
AntlrToken >> text [
	"Answer the piece of the source, or the text that an action gave me. Behind the last character of the source there is only its end."

	^ text ifNil: [
			  start > source size
				  ifTrue: [ '<EOF>' ]
				  ifFalse: [ source copyFrom: start to: stop ] ]
]

{ #category : 'accessing' }
AntlrToken >> text: anObject [

	text := anObject
]

{ #category : 'accessing' }
AntlrToken >> type [

	^ type
]

{ #category : 'accessing' }
AntlrToken >> type: anObject [

	type := anObject
]
