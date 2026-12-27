"
I test visitors and listeners.
"
Class {
	#name : 'AntlrTreeReadingTest',
	#superclass : 'TestCase',
	#instVars : [
		'grammar'
	],
	#category : 'ANTLR-Tests-Runtime',
	#package : 'ANTLR-Tests',
	#tag : 'Runtime'
}

{ #category : 'running' }
AntlrTreeReadingTest >> setUp [

	super setUp.
	grammar := AntlrGrammar fromString: 'grammar G;
s : e EOF ;
e : e ''+'' e # Sum
  | ''-'' e # Opposite
  | INT # number
  | ''('' p '')'' # group ;
p : ''('' p '')'' | e ;
INT : [0-9]+ ;
WS : [ \n]+ -> skip ;'
]

{ #category : 'tests' }
AntlrTreeReadingTest >> testListenerAfterParsing [

	| listener |
	listener := AntlrEventListener new.
	listener walk: (grammar parse: '1 + 2').
	self assert: listener events equals: { 'sum begins at 1'. '1'. '+'. '2'. 'sum ends at 2'. '<EOF>'. 's ends' }
]

{ #category : 'tests' }
AntlrTreeReadingTest >> testListenerHearsOfErrors [

	| parser listener |
	parser := grammar parserOn: '1 + 2 )'.
	listener := AntlrEventListener new.
	listener walk: parser parse.
	self assert: (listener events select: [ :each | each beginsWith: 'error' ]) equals: #( 'error )' )
]

{ #category : 'tests' }
AntlrTreeReadingTest >> testListenerWhileParsing [
	"The label is not known when a node begins, and the number was read before the sum began."

	| listener |
	listener := AntlrEventListener new.
	(grammar parserOn: '1 + 2')
		addListener: listener;
		parse.
	self assert: listener events equals: { '1'. '+'. '2'. 'sum ends at 2'. '<EOF>'. 's ends' }
]

{ #category : 'tests' }
AntlrTreeReadingTest >> testListenerWithoutTree [

	| parser listener |
	listener := AntlrEventListener new.
	parser := grammar parserOn: '1 + 2'.
	parser
		isBuildingTree: false;
		addListener: listener.
	self assertEmpty: parser parse children.
	self assert: listener events last equals: 's ends'
]

{ #category : 'tests' }
AntlrTreeReadingTest >> testVisitorFallsBackToTheRule [

	self assert: (AntlrSumVisitor new visit: (grammar parse: '- 1')) equals: 'Opposite'
]

{ #category : 'tests' }
AntlrTreeReadingTest >> testVisitorUsesLabels [

	self assert: (AntlrSumVisitor new visit: (grammar parse: '1 + 2 + 39')) equals: 42
]

{ #category : 'tests' }
AntlrTreeReadingTest >> testVisitorWithoutMethod [
	"The rules s and p have none, so their result is the one of their node."

	| tree |
	tree := grammar parse: '((1 + 2))'.
	self assert: (AntlrSumVisitor new visit: (tree allNamed: 'p') first) equals: 3
]
