"
I test the blocks that stand for the code in a grammar.
"
Class {
	#name : 'AntlrEmbeddedCodeTest',
	#superclass : 'TestCase',
	#category : 'ANTLR-Tests-Runtime',
	#package : 'ANTLR-Tests',
	#tag : 'Runtime'
}

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> problemsOf: aString code: aBlock [

	^ [
		  AntlrGrammar fromString: aString code: aBlock.
		  '' ]
		  on: AntlrGrammarError
		  do: [ :error | error messageText ]
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testBlockForNothing [

	self
		assert: (self problemsOf: 'lexer grammar L; A : ''a'' ;' code: [ :code | code action: 1 of: 'A' do: [ ] ])
		equals: 'error: there is a block for the action 1 of the rule A, which does not exist'
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testIgnoredActions [

	| source |
	source := 'lexer grammar L; A : ''a'' {hello} ;'.
	self assert: (self problemsOf: source code: [ :code | code ignoreActions ]) equals: ''.
	self
		assert: (self problemsOf: source , ' B : {x}? ''b'' ;' code: [ :code | code ignoreActions ])
		equals: 'error: 1:39: the predicate 1 of the rule B has no block in Pharo: {x}'
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testLexerAction [

	| grammar texts |
	texts := OrderedCollection new.
	grammar := AntlrGrammar fromString: 'lexer grammar L; A : ''a'' {first} ''b'' {second} ;' code: [ :code |
			           code action: 1 of: 'A' do: [ :lexer | texts add: lexer text ].
			           code action: 2 of: 'A' do: [ :lexer | texts add: lexer text ] ].
	grammar tokensOf: 'ab'.
	self assert: texts asArray equals: #( 'a' 'ab' )
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testLexerPredicate [

	| grammar |
	grammar := AntlrGrammar
		           fromString: 'lexer grammar L; FIRST : {column == 0}? ''a'' ; A : ''a'' ;'
		           code: [ :code | code predicate: 1 of: 'FIRST' do: [ :lexer | lexer tokenColumn = 0 ] ].
	self assert: ((grammar tokensOf: 'aa') collect: [ :each | each type ]) equals: #( 1 2 -1 )
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testLexerPredicateBehindACharacter [
	"The predicate sees the character before it."

	| grammar |
	grammar := AntlrGrammar
		           fromString: 'lexer grammar L; EVEN : [0-9] {even}? ; ODD : [0-9] ;'
		           code: [ :code | code predicate: 1 of: 'EVEN' do: [ :lexer | (lexer peek: -1) digitValue even ] ].
	self assert: ((grammar tokensOf: '1243') collect: [ :each | each type ]) equals: #( 2 1 1 2 -1 )
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testMembersNeedAClass [

	| source |
	source := 'lexer grammar L; @members { int count; } A : ''a'' ;'.
	self
		assert: (self problemsOf: source code: [ ])
		equals: 'error: 1:26: the code @members needs a class in Pharo: give one with lexerClass:'.
	self assert: (self problemsOf: source code: [ :code | code lexerClass: AntlrLexer ]) equals: ''
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testMissingBlocks [

	self
		assert: (self problemsOf: 'lexer grammar L; A : ''a'' {hello} ; B : {x}? ''b'' ;' code: [ ])
		equals: (String lf join: #( 'error: 1:25: the action 1 of the rule A has no block in Pharo: {hello}'
				    'error: 1:39: the predicate 1 of the rule B has no block in Pharo: {x}' ))
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testSuperClassNeedsAClass [

	self
		assert: (self problemsOf: 'lexer grammar L; options { superClass = Base; } A : ''a'' ;' code: [ ])
		equals: 'error: 1:40: the option superClass = Base needs a class in Pharo: give one with lexerClass:'
]
