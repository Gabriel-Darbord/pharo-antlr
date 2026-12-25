"
I test the pages of the inspector for a grammar and for a tree.
"
Class {
	#name : 'AntlrInspectorTest',
	#superclass : 'TestCase',
	#instVars : [
		'grammar',
		'window'
	],
	#category : 'ANTLR-Tests-Inspector',
	#package : 'ANTLR-Tests',
	#tag : 'Inspector'
}

{ #category : 'running' }
AntlrInspectorTest >> open: aPresenter [

	window := aPresenter open.
	^ aPresenter
]

{ #category : 'running' }
AntlrInspectorTest >> setUp [

	super setUp.
	grammar := AntlrGrammar fromString: 'grammar Calc;
start: e EOF;
e: e ''*'' e # times
 | INT # number ;
INT: [0-9]+ ;
fragment X: [a-z] ;
WS: [ \r\n]+ -> skip ;'
]

{ #category : 'running' }
AntlrInspectorTest >> tearDown [

	window ifNotNil: [ window close ].
	super tearDown
]

{ #category : 'tests - grammar' }
AntlrInspectorTest >> testKindOfRules [

	| presenter modes |
	presenter := AntlrRulesPresenter on: grammar.
	self
		assert: (grammar allRules collect: [ :each | presenter kindOf: each ] as: Array)
		equals: #( 'parser' 'parser' 'lexer' 'lexer' 'fragment' 'lexer' ).
	modes := AntlrGrammar fromString: 'lexer grammar L; A: ''a'' -> mode(M); mode M; B: ''b'';'.
	self assert: (presenter kindOf: modes allRules last) equals: 'lexer, M'
]

{ #category : 'tests - grammar' }
AntlrInspectorTest >> testRulesShowTheirSource [

	| presenter |
	presenter := self open: (AntlrRulesPresenter on: grammar).
	self assert: (presenter rules items collect: [ :each | each name ] as: Array) equals: #( 'start' 'e' 'T__0' 'INT' 'X' 'WS' ).
	self assert: presenter source text asString equals: 'start: e EOF;'.
	presenter rules selectIndex: 5.
	self assert: presenter source text asString equals: 'fragment X: [a-z] ;'
]

{ #category : 'tests - tree' }
AntlrInspectorTest >> testTreeColorsErrors [

	| presenter tree |
	tree := (grammar parserOn: '1 2') parse.
	presenter := AntlrTreePresenter on: tree.
	self assert: (presenter colorOf: tree children first) isNil.
	self assert: (presenter colorOf: tree children second) isNotNil
]

{ #category : 'tests - tree' }
AntlrInspectorTest >> testTreeNamesItsNodes [

	| tree nodes |
	tree := grammar parse: '1 * 23'.
	nodes := tree select: [ :each | true ].
	self
		assert: (nodes collect: [ :each | each inspectorName ])
		equals: #( 'start' 'e # times' 'e # number' 'INT' '''*''' 'e # number' 'INT' 'EOF' ).
	self assert: nodes second inspectorText equals: '1 * 23'
]

{ #category : 'tests - tree' }
AntlrInspectorTest >> testTreeSelectsTheTextOfANode [

	| presenter |
	presenter := self open: (AntlrTreePresenter on: (grammar parse: '1 *
23')).
	presenter nodes selectPath: #( 1 1 3 ).
	self assert: presenter source selectedText asString equals: '23'
]

{ #category : 'tests - tree' }
AntlrInspectorTest >> testTreeWithoutText [

	| tree |
	tree := (AntlrGrammar fromString: 'grammar E; s: ; A: ''a'';') parse: ''.
	self assert: tree inspectorText equals: ''.
	self assert: (self open: (AntlrTreePresenter on: tree)) source text asString equals: ''
]

{ #category : 'tests - grammar' }
AntlrInspectorTest >> testTryFromAnotherRule [

	| presenter |
	presenter := AntlrTrialPresenter on: grammar.
	presenter startRule selectIndex: 2.
	presenter text: '7'.
	presenter parse.
	self assert: presenter trees nodes roots first asTreeString equals: '(e 7)'.
	self assertEmpty: presenter errors items
]

{ #category : 'tests - grammar' }
AntlrInspectorTest >> testTryIsForParsersOnly [

	| pages lexer |
	lexer := AntlrGrammar fromString: 'lexer grammar L; A: ''a'';'.
	pages := {
		         grammar.
		         lexer } collect: [ :each |
			         | context |
			         context := StInspectionContext new.
			         each inspectionTrialContext: context.
			         context isActive ].
	self assert: pages equals: #( true false )
]

{ #category : 'tests - grammar' }
AntlrInspectorTest >> testTryShowsTreeAndErrors [

	| presenter |
	presenter := self open: (AntlrTrialPresenter on: grammar).
	presenter text: '1 *
* 2'.
	presenter parseButton click.
	self assert: presenter trees nodes roots first asTreeString equals: '(start (e (e 1) * (e * 2)) <EOF>)'.
	self
		assert: (presenter errors items collect: [ :each | each printString ])
		equals: #( 'line 2:0 extraneous input ''*'' expecting INT' ).
	presenter errors selectIndex: 1.
	self assert: presenter trees source selectionInterval equals: (5 to: 5)
]
