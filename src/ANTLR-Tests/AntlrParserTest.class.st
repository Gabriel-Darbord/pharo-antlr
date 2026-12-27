"
I test the trees that a parser makes, and what it says about texts with errors.
"
Class {
	#name : 'AntlrParserTest',
	#superclass : 'TestCase',
	#instVars : [
		'grammar'
	],
	#category : 'ANTLR-Tests-Runtime',
	#package : 'ANTLR-Tests',
	#tag : 'Runtime'
}

{ #category : 'helpers' }
AntlrParserTest >> errorsOf: aString [
	"Answer the errors and the tree that was made in spite of them."

	| parser tree |
	parser := grammar parserOn: aString.
	tree := parser parse.
	^ (parser errors collect: [ :each | each printString ] as: OrderedCollection)
		  add: tree asTreeString;
		  asArray
]

{ #category : 'helpers' }
AntlrParserTest >> grammarWith: rules [

	^ AntlrGrammar fromString: 'grammar G; ' , rules , ' INT : [0-9]+ ; ID : [a-z]+ ; WS : [ \n]+ -> skip ;'
]

{ #category : 'running' }
AntlrParserTest >> setUp [

	super setUp.
	grammar := self grammarWith: 's : e EOF ;
	e : <assoc=right> left=e op=''^'' right=e # power
	  | e ''*'' e # product
	  | e ''+'' e # sum
	  | ''-'' e # opposite
	  | INT # number
	  | ''('' items+=e ('','' items+=e)* '')'' # list ;'
]

{ #category : 'tests - trees' }
AntlrParserTest >> testAlternative [

	grammar := self grammarWith: 's : ID | INT | ID INT ;'.
	self assert: (grammar parse: 'a 1') alternative equals: 3
]

{ #category : 'tests - trees' }
AntlrParserTest >> testAssociativity [

	self assert: (grammar parse: '1+2+3') asTreeString equals: '(s (e (e (e 1) + (e 2)) + (e 3)) <EOF>)'.
	self assert: (grammar parse: '1^2^3') asTreeString equals: '(s (e (e 1) ^ (e (e 2) ^ (e 3))) <EOF>)'
]

{ #category : 'tests - errors' }
AntlrParserTest >> testErrorInOperatorWithTwoAlternatives [
	"The minus is in two alternatives, and they group on different sides. ANTLR looks at each call alone when it decides whether the loop of the operators was called by itself."

	grammar := AntlrGrammar fromString: 'grammar G; s : e EOF ;
	e : ''*'' e | e ''.'' e | ID | <assoc=right> e (''+''|''-'') e | e ''>'' e | e ''-'' e ;
	ID : [a-z] ; WS : [ ] -> skip ;'.
	self
		assert: (self errorsOf: 'a - b - c d')
		equals: #( 'line 1:10 extraneous input ''d'' expecting <EOF>' '(s (e (e a) - (e (e b) - (e c))) d <EOF>)' )
]

{ #category : 'tests - errors' }
AntlrParserTest >> testExtraToken [

	self assert: (self errorsOf: '1 a') equals: #( 'line 1:2 extraneous input ''a'' expecting <EOF>'
	   '(s (e 1) a <EOF>)' )
]

{ #category : 'tests - trees' }
AntlrParserTest >> testLabelOfASet [

	grammar := self grammarWith: 's : (first=(ID | INT))+ EOF ;'.
	self assert: ((grammar parse: 'a 1') at: 'first') text equals: '1'
]

{ #category : 'tests - trees' }
AntlrParserTest >> testLabels [

	| node |
	node := (grammar parse: '1^2') childNamed: 'e'.
	self assert: node label equals: 'power'.
	self assert: (node at: 'left') text equals: '1'.
	self assert: (node at: 'right') label equals: 'number'.
	self assert: (node at: 'op') text equals: '^'
]

{ #category : 'tests - trees' }
AntlrParserTest >> testListLabel [

	| node |
	node := (grammar parse: '(1, 2, 3)') childNamed: 'e'.
	self assert: ((node at: 'items') collect: [ :each | each text ]) equals: #( '1' '2' '3' ).
	self assertEmpty: ((node at: 'items') first at: 'items')
]

{ #category : 'tests - trees' }
AntlrParserTest >> testLoops [

	grammar := self grammarWith: 's : ID* (INT ID)+ INT? (ID | INT ID)? EOF ;'.
	self assert: (grammar parse: 'a b 1 c 2 d 3') asTreeString equals: '(s a b 1 c 2 d 3 <EOF>)'
]

{ #category : 'tests - errors' }
AntlrParserTest >> testMessageOfParseError [

	self
		should: [ grammar parse: '1 + * 2 )' ]
		raise: AntlrParseError
		whoseDescriptionIncludes: 'line 1:4 extraneous input ''*'' expecting '
		description: 'the place and the sentence of the first error'.
	[ grammar parse: '1 + * 2 )' ]
		on: AntlrParseError
		do: [ :error | self assert: error messageText lines size equals: error errors size ]
]

{ #category : 'tests - errors' }
AntlrParserTest >> testMismatchedToken [

	self
		assert: (self errorsOf: '(1')
		equals: #( 'line 1:2 mismatched input ''<EOF>'' expecting {'','', '')''}'
		   '(s (e ( (e 1)) <EOF>)' )
]

{ #category : 'tests - errors' }
AntlrParserTest >> testMissingToken [

	grammar := self grammarWith: 's : ''('' ID '')'' INT EOF ;'.
	self assert: (self errorsOf: '(a 1') equals: #( 'line 1:3 missing '')'' at ''1''' '(s ( a <missing '')''> 1 <EOF>)' )
]

{ #category : 'tests - trees' }
AntlrParserTest >> testNavigation [

	| tree sum |
	tree := grammar parse: ' 1 + 2 * 3'.
	sum := tree childNamed: 'e'.
	self assert: (sum tokenNamed: '''+''') column equals: 3.
	self assert: (sum childrenNamed: 'e') size equals: 2.
	self assert: (sum rules second childrenNamed: 'e') size equals: 2.
	self assert: (tree allNamed: 'e') size equals: 5.
	self assert: sum rules second root equals: tree
]

{ #category : 'tests - errors' }
AntlrParserTest >> testNoRecovery [

	| parser |
	parser := (grammar parserOn: '1 1 1')
		          recovery: AntlrNoRecovery new;
		          yourself.
	self should: [ parser parse ] raise: AntlrParseError
]

{ #category : 'tests - errors' }
AntlrParserTest >> testNoViableAlternative [

	grammar := self grammarWith: 's : ID INT | ID ID ;'.
	self
		assert: (self errorsOf: 'a (')
		equals: #( 'line 1:2 token recognition error at: ''(''' 'line 1:3 no viable alternative at input ''a'''
			   '(s a)' )
]

{ #category : 'tests - trees' }
AntlrParserTest >> testNonGreedyLoop [

	grammar := self grammarWith: 's : .*? INT rest ; rest : .* ;'.
	self assert: (grammar parse: 'a b 1 c 2') asTreeString equals: '(s a b 1 (rest c 2))'
]

{ #category : 'tests - trees' }
AntlrParserTest >> testOtherStartRule [

	self assert: (grammar parse: '1+2' from: 'e') asTreeString equals: '(e (e 1) + (e 2))'.
	self should: [ grammar parse: '1' from: 'x' ] raise: AntlrRunError
]

{ #category : 'tests - errors' }
AntlrParserTest >> testParseSignals [

	| tree |
	self should: [ grammar parse: '1+' ] raise: AntlrParseError.
	tree := [ grammar parse: '1 2' ]
		        on: AntlrParseError
		        do: [ :error | error return: error tree ].
	self assert: tree asTreeString equals: '(s (e 1) 2 <EOF>)'
]

{ #category : 'tests - trees' }
AntlrParserTest >> testPrecedence [

	self assert: (grammar parse: '1+2*3') asTreeString equals: '(s (e (e 1) + (e (e 2) * (e 3))) <EOF>)'.
	self assert: (grammar parse: '1*2+3') asTreeString equals: '(s (e (e (e 1) * (e 2)) + (e 3)) <EOF>)'
]

{ #category : 'tests - trees' }
AntlrParserTest >> testPrefixOperator [

	self assert: (grammar parse: '-1^2+3') asTreeString equals: '(s (e - (e (e (e 1) ^ (e 2)) + (e 3))) <EOF>)'
]

{ #category : 'tests - trees' }
AntlrParserTest >> testText [
	"The text of a node has only what the parser saw. The source text has the spaces too."

	| product |
	product := ((grammar parse: ' 1 + 2 * 3') childNamed: 'e') rules second.
	self assert: product text equals: '2*3'.
	self assert: product sourceText equals: '2 * 3'
]
