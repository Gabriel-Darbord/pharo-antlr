"
I test how a parser chooses between alternatives.
"
Class {
	#name : 'AntlrPredictionTest',
	#superclass : 'TestCase',
	#category : 'ANTLR-Tests-Runtime',
	#package : 'ANTLR-Tests',
	#tag : 'Runtime'
}

{ #category : 'helpers' }
AntlrPredictionTest >> parse: aString with: aGrammar [
	"Answer the tree and what the parser tells about its decisions."

	| parser |
	parser := (AntlrGrammar fromString: aGrammar) parserOn: aString.
	parser reportDecisions.
	^ { parser parse asTreeString } , (parser errors collect: [ :each | each printString ])
]

{ #category : 'tests' }
AntlrPredictionTest >> testAmbiguityTakesTheFirst [

	self
		assert: (self parse: 'a' with: 'grammar G; s : x EOF ; x : A | y ; y : A ; A : ''a'' ;')
		equals: #( '(s (x a) <EOF>)' 'line 1:0 reportAttemptingFullContext d=0 (x), input=''a''' )
]

{ #category : 'tests' }
AntlrPredictionTest >> testEndOfSourceDecides [
	"Every alternative can come to the end of the first rule without a token, and the source ends there."

	#( #( 'grammar G; s : A y? ; y : ; A : [a] ;' 'a' '(s a y)' ) #( 'grammar G; s : r ; r : | ; A : [a] ;'
	      '' '(s r)' ) #( 'grammar G; s : A ( | ) ; A : [a] ;' 'a' '(s a)' ) ) do: [ :each |
		self assert: ((AntlrGrammar fromString: each first) parse: each second) asTreeString equals: each last ]
]

{ #category : 'tests' }
AntlrPredictionTest >> testEndOfSourceWithPredicates [

	| grammar |
	grammar := AntlrGrammar fromString: 'grammar G; s : A eos ; eos : {false}? | {true}? ; A : ''a'' ;' code: [ :code |
			           code
				           predicate: 1 of: 'eos' do: [ false ];
				           predicate: 2 of: 'eos' do: [ true ] ].
	self assert: (grammar parse: 'a') asTreeString equals: '(s a eos)'
]

{ #category : 'tests' }
AntlrPredictionTest >> testExactAmbiguity [

	| parser |
	parser := (AntlrGrammar fromString: 'grammar G; s : x EOF ; x : A | y ; y : A ; A : ''a'' ;') parserOn: 'a'.
	parser
		reportDecisions;
		predictionMode: #exactLL;
		parse.
	self assert: parser errors last printString equals: 'line 1:0 reportAmbiguity d=0 (x): ambigAlts={1, 2}, input=''a'''
]

{ #category : 'tests' }
AntlrPredictionTest >> testFullContext [
	"Without the rules around it, x can be followed by B in both alternatives of its option."

	self
		assert: (self
				 parse: '$ 34 abc'
				 with:
				 'grammar T; s : ''$'' a | ''@'' b ; a : e ID ; b : e INT ID ; e : INT | ; ID : ''a''..''z''+ ; INT : ''0''..''9''+ ; WS : (''\n'' | '' '') -> skip ;')
		equals: #( '(s $ (a (e 34) abc))' 'line 1:5 reportAttemptingFullContext d=1 (e), input=''34abc'''
			   'line 1:2 reportContextSensitivity d=1 (e), input=''34''' )
]

{ #category : 'tests' }
AntlrPredictionTest >> testLongChainOfAmbiguousOperators [
	"The minus is in two alternatives, so each loop around it must be looked at. When all the stacks are compared with each other, this takes longer than a test may take."

	| grammar text |
	grammar := AntlrGrammar fromString:
		           'grammar G; s : e EOF ; e : ''*'' e | ID | <assoc=right> e (''+'' | ''-'') e | e ''>'' e | e ''-'' e ; ID : [a-z] ; WS : '' '' -> skip ;'.
	text := String streamContents: [ :stream | (1 to: 401) do: [ :each | stream << 'a' ] separatedBy: [ stream << ' - ' ] ].
	self assert: ((grammar parse: text) asTreeString occurrencesOf: $a) equals: 401
]

{ #category : 'tests' }
AntlrPredictionTest >> testManyTokens [
	"No number of tokens is enough for all texts here."

	| grammar |
	grammar := AntlrGrammar fromString: 'grammar G; s : A+ B | A+ C ; A : ''a'' ; B : ''b'' ; C : ''c'' ;'.
	self assert: (grammar parse: 'aaaaab') alternative equals: 1.
	self assert: (grammar parse: 'aaaaaaaac') alternative equals: 2
]

{ #category : 'tests' }
AntlrPredictionTest >> testNestedAlternatives [

	| grammar |
	grammar := AntlrGrammar fromString: 'grammar G; s : e ''.'' | e ''!'' ; e : ''('' e '')'' | I ; I : [0-9]+ ;'.
	self assert: (grammar parse: '((((1))))!') alternative equals: 2
]

{ #category : 'tests' }
AntlrPredictionTest >> testPredicateChooses [

	| allowed grammar |
	allowed := false.
	grammar := AntlrGrammar
		           fromString: 'grammar G; s : {this.old()}? A | A ; A : ''a'' ;'
		           code: [ :code | code predicate: 1 of: 's' do: [ allowed ] ].
	self assert: (grammar parse: 'a') alternative equals: 2.
	allowed := true.
	self assert: (grammar parse: 'a') alternative equals: 1
]

{ #category : 'tests' }
AntlrPredictionTest >> testPredicateFails [

	| grammar parser |
	grammar := AntlrGrammar
		           fromString: 'grammar G; s : A {false}?<fail=''not now''> ; A : ''a'' ;'
		           code: [ :code | code predicate: 1 of: 's' do: [ false ] ].
	parser := grammar parserOn: 'a'.
	parser parse.
	self assert: parser errors first printString equals: 'line 1:1 rule s not now'
]

{ #category : 'tests' }
AntlrPredictionTest >> testSecondParseIsTheSame [
	"The decisions that are kept from the first parse must not change the second one."

	| grammar first |
	grammar := AntlrGrammar fromString: 'grammar G; s : (x ''.'')+ ; x : e ID | e INT ID ; e : INT | ; ID : [a-z]+ ; INT : [0-9]+ ;'.
	first := (grammar parse: '34a.b.5c.') asTreeString.
	self assert: (grammar parse: '34a.b.5c.') asTreeString equals: first.
	grammar parserAutomaton forget.
	self assert: (grammar parse: '34a.b.5c.') asTreeString equals: first
]
