"
I am a word of a grammar file, with its place.

Internal representation
	type: a Symbol, such as #ruleName, #tokenName, #string, #action, #eof, or the punctuation itself, such as #':'
	text: my text; for an action or arguments, without the braces or brackets
	start, stop: the places in the source of my first and last characters
	line: my line, from 1
	column: my column, from 0 as in ANTLR
	sourceName: the name of the file I was read from
"
Class {
	#name : 'AntlrGrammarToken',
	#superclass : 'Object',
	#instVars : [
		'type',
		'text',
		'start',
		'stop',
		'line',
		'column',
		'sourceName'
	],
	#category : 'ANTLR-Grammar-Reading',
	#package : 'ANTLR-Grammar',
	#tag : 'Reading'
}

{ #category : 'accessing' }
AntlrGrammarToken >> column [

	^ column
]

{ #category : 'accessing' }
AntlrGrammarToken >> column: anObject [

	column := anObject
]

{ #category : 'accessing' }
AntlrGrammarToken >> line [

	^ line
]

{ #category : 'accessing' }
AntlrGrammarToken >> line: anObject [

	line := anObject
]

{ #category : 'printing' }
AntlrGrammarToken >> printOn: aStream [

	aStream
		<< type;
		<< ' ';
		print: text;
		<< ' at ';
		print: line;
		<< ':';
		print: column
]

{ #category : 'accessing' }
AntlrGrammarToken >> sourceName [

	^ sourceName
]

{ #category : 'accessing' }
AntlrGrammarToken >> sourceName: anObject [

	sourceName := anObject
]

{ #category : 'accessing' }
AntlrGrammarToken >> start [

	^ start
]

{ #category : 'accessing' }
AntlrGrammarToken >> start: anObject [

	start := anObject
]

{ #category : 'accessing' }
AntlrGrammarToken >> stop [

	^ stop
]

{ #category : 'accessing' }
AntlrGrammarToken >> stop: anObject [

	stop := anObject
]

{ #category : 'accessing' }
AntlrGrammarToken >> text [

	^ text
]

{ #category : 'accessing' }
AntlrGrammarToken >> text: anObject [

	text := anObject
]

{ #category : 'accessing' }
AntlrGrammarToken >> type [

	^ type
]

{ #category : 'accessing' }
AntlrGrammarToken >> type: anObject [

	type := anObject
]
