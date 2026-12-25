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

{ #category : 'helpers' }
AntlrEmbeddedCodeTest >> problemsOf: aString code: aBlock [

	^ [
		  AntlrGrammar fromString: aString code: aBlock.
		  '' ]
		  on: AntlrGrammarError
		  do: [ :error | error messageText ]
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testArguments [

	| grammar |
	grammar := AntlrGrammar
		           fromString:
		           'grammar G; s : list[2] EOF ; list[int depth] : A list[$depth - 1] | {$depth == 0}? B ; A : ''a'' ; B : ''b'' ;'
		           code: [ :code |
				           code arguments: 1 of: 's' do: [ #( 2 ) ].
				           code arguments: 1 of: 'list' do: [ :parser :node | { ((node at: 'depth') - 1) } ].
				           code predicate: 1 of: 'list' do: [ :parser :node | (node at: 'depth') = 0 ] ].
	self assert: (grammar parse: 'aab') asTreeString equals: '(s (list a (list a (list b))) <EOF>)'.
	self should: [ grammar parse: 'ab' ] raise: AntlrParseError
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testBlockForNothing [

	self
		assert: (self problemsOf: 'lexer grammar L; A : ''a'' ;' code: [ :code | code action: 1 of: 'A' do: [ ] ])
		equals: 'error: there is a block for the action 1 of the rule A, which does not exist'
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testBlocksAroundARule [
	"The block for @after does not run when the rule had an error."

	| grammar events |
	events := OrderedCollection new.
	grammar := AntlrGrammar
		           fromString: 'grammar G; s @init {a} @after {b} : A B ; catch [Exception e] {c} finally {d} A : ''a'' ; B : ''b'' ;'
		           code: [ :code |
				           code beginning: 's' do: [ events add: #beginning ].
				           code end: 's' do: [ :parser :node | events add: node stop text ].
				           code error: 's' do: [ :parser :node :error | events add: error messageText ].
				           code finally: 's' do: [ events add: #finally ] ].
	grammar parse: 'ab'.
	self assert: events asArray equals: #( beginning 'b' finally ).
	events removeAll.
	grammar parse: 'aa'.
	self assert: events asArray equals: { #beginning. 'mismatched input ''a'' expecting ''b'''.
	#finally }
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
AntlrEmbeddedCodeTest >> testMessageOfAPredicate [

	| grammar messages |
	grammar := AntlrGrammar
		           fromString: 'grammar G; s : {no}?<fail={text}> A | A {no}?<fail=''not here''> ; A : ''a'' ;'
		           code: [ :code |
				           code predicate: 1 of: 's' do: [ true ].
				           code predicate: 2 of: 's' do: [ false ].
				           code message: 1 of: 's' do: [ 'never' ] ].
	messages := [
		            grammar parse: 'a'.
		            '' ]
		            on: AntlrParseError
		            do: [ :error | error errors collect: [ :each | each messageText ] as: Array ].
	self assert: messages equals: ''
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testMissingBlocks [

	self
		assert: (self problemsOf: 'lexer grammar L; A : ''a'' {hello} ; B : {x}? ''b'' ;' code: [ ])
		equals: (String lf join: #( 'error: 1:25: the action 1 of the rule A has no block in Pharo: {hello}'
				    'error: 1:39: the predicate 1 of the rule B has no block in Pharo: {x}' ))
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testMissingBlocksOfAParser [

	self
		assert: (self problemsOf: 'grammar G; s @init {a} : x[1] ; x[int i] : {b}? A ; A : ''a'' ;' code: [ ])
		equals: (String lf join: #( 'error: 1:19: the init of the rule s has no block in Pharo: {a}'
				    'error: 1:25: the arguments 1 of the rule s has no block in Pharo: {1}'
				    'error: 1:43: the predicate 1 of the rule x has no block in Pharo: {b}' ))
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testNodeClass [
	"A node that begins with an operand of its own rule has no number, as in Java."

	| grammar |
	grammar := AntlrGrammar
		           fromString: 'grammar G; options { contextSuperClass = Node; } s : A e | e ; e : e ''+'' e | A ; A : ''a'' ;'
		           code: [ :code | code nodeClass: AntlrNumberedTree ].
	self assert: (grammar parse: 'a+a') asTreeString equals: '(s:2 (e (e:1 a) + (e:1 a)))'
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testParserPredicateChoosesAnAlternative [

	| grammar isKeyword |
	isKeyword := true.
	grammar := AntlrGrammar
		           fromString: 'grammar G; s : {keyword}? A # Keyword | A # Name ; A : ''a'' ;'
		           code: [ :code | code predicate: 1 of: 's' do: [ isKeyword ] ].
	self assert: (grammar parse: 'a') label equals: 'Keyword'.
	isKeyword := false.
	self assert: (grammar parse: 'a') label equals: 'Name'
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testSuperClassNeedsAClass [

	self
		assert: (self problemsOf: 'lexer grammar L; options { superClass = Base; } A : ''a'' ;' code: [ ])
		equals: 'error: 1:40: the option superClass = Base needs a class in Pharo: give one with lexerClass:'
]

{ #category : 'tests' }
AntlrEmbeddedCodeTest >> testTranslator [

	| grammar pieces |
	pieces := OrderedCollection new.
	grammar := AntlrGrammar fromString: 'grammar G; s : {yes}? A {done} ; A : ''a'' {more} ;' code: [ :code |
			           code translator: [ :text :kind :rule |
					           pieces add: {
							           text.
							           kind.
							           rule }.
					           [ true ] ] ].
	self assert: (grammar parse: 'a') asTreeString equals: '(s a)'.
	self assertCollection: pieces hasSameElements: #( #( 'yes' predicate 's' ) #( 'done' action 's' ) #( 'more' action 'A' ) )
]
