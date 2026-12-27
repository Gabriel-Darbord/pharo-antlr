"
I test how a lexer cuts a text into tokens.
"
Class {
	#name : 'AntlrLexerTest',
	#superclass : 'TestCase',
	#category : 'ANTLR-Tests-Runtime',
	#package : 'ANTLR-Tests',
	#tag : 'Runtime'
}

{ #category : 'tests' }
AntlrLexerTest >> lex: aString with: aGrammar [
	"Answer the name and the text of each token before the end."

	| grammar |
	grammar := AntlrGrammar fromString: aGrammar.
	^ ' ' join: ((grammar tokensOf: aString) allButLast collect: [ :each |
				   String streamContents: [ :stream |
					   stream << (grammar lexer vocabulary displayNameAt: each type) << ':' << (AntlrToken visibleFormOf: each text) ] ])
]

{ #category : 'tests' }
AntlrLexerTest >> testCaseInsensitive [

	self
		assert: (self
				 lex: 'SeLect x'
				 with: 'lexer grammar L; options { caseInsensitive = true; } S : ''select'' ; ID : [a-z]+ ; WS : '' '' -> skip ;')
		equals: '''select'':SeLect ID:x'
]

{ #category : 'tests' }
AntlrLexerTest >> testCaseInsensitiveTitlecase [
	"The titlecase letter of a literal stands for its lowercase and its uppercase letter, but not for itself."

	| upper title lower lexer |
	upper := 16r1C4 asCharacter asString.
	title := 16r1C5 asCharacter asString.
	lower := 16r1C6 asCharacter asString.
	lexer := (AntlrGrammar fromString: ('lexer grammar L; options \{ caseInsensitive = true; \} T : ''{1}'' ;' format: { title }))
		         lexerOn: title , upper , lower.
	self assert: (lexer tokens allButLast collect: [ :each | each text ] as: Array) equals: {
			upper.
			lower }.
	self assert: lexer errors size equals: 1
]

{ #category : 'tests' }
AntlrLexerTest >> testChannel [

	| grammar tokens |
	grammar := AntlrGrammar fromString:
		           'lexer grammar L; channels { NOTES } A : [a] ; WS : '' '' -> channel(HIDDEN) ; N : ''#'' -> channel(NOTES) ;'.
	tokens := grammar tokensOf: 'a #'.
	self assert: (tokens collect: [ :each | each channel ]) equals: #( 0 1 2 0 )
]

{ #category : 'tests' }
AntlrLexerTest >> testCharacterBeyondThePlane [
	"A character counts as one, also when its code is above 65535."

	| grammar tokens source |
	grammar := AntlrGrammar fromString: 'lexer grammar L; SMILE : [\u{1F600}-\u{1F64F}]+ ; A : ''a'' ;'.
	source := String with: 16r1F600 asCharacter with: 16r1F64F asCharacter with: $a.
	tokens := grammar tokensOf: source.
	self assert: (tokens collect: [ :each | each type ]) equals: #( 1 2 -1 ).
	self assert: (tokens collect: [ :each | each column ]) equals: #( 0 2 3 ).
	self assert: tokens first stop equals: 2
]

{ #category : 'tests' }
AntlrLexerTest >> testEndOfTextInARule [

	self
		assert: (self lex: 'a a' with: 'lexer grammar L; LAST : ''a'' EOF ; A : ''a'' ; WS : '' '' -> skip ;')
		equals: '''a'':a LAST:a'
]

{ #category : 'tests' }
AntlrLexerTest >> testError [

	| lexer |
	lexer := (AntlrGrammar fromString: 'lexer grammar L; A : ''abc'' ;') lexerOn: ('ab{1}abc?' format: { String lf }).
	self assert: (lexer tokens collect: [ :each | each type ]) equals: #( 1 -1 ).
	self
		assert: (lexer errors collect: [ :each | each printString ] as: Array)
		equals: #( 'line 1:0 token recognition error at: ''ab\n''' 'line 2:3 token recognition error at: ''?''' )
]

{ #category : 'tests' }
AntlrLexerTest >> testFirstRuleWins [

	self assert: (self lex: 'if' with: 'lexer grammar L; ID : [a-z]+ ; IF : ''if'' ;') equals: 'ID:if'
]

{ #category : 'tests' }
AntlrLexerTest >> testGreedyLoop [

	self assert: (self lex: '<a><b>' with: 'lexer grammar L; T : ''<'' .* ''>'' ;') equals: 'T:<a><b>'
]

{ #category : 'tests' }
AntlrLexerTest >> testLongestMatch [

	self
		assert: (self lex: 'iffy if' with: 'lexer grammar L; IF : ''if'' ; ID : [a-z]+ ; WS : '' '' -> skip ;')
		equals: 'ID:iffy ''if'':if'
]

{ #category : 'tests' }
AntlrLexerTest >> testManyRules [
	"The Java test suite has this test too, because of limits that Pharo does not have."

	| grammar |
	grammar := AntlrGrammar fromString: (String streamContents: [ :stream |
				            stream << 'lexer grammar L; WS: [ \t\r\n]+ -> skip;'.
				            0 to: 3999 do: [ :each | stream << (' KW{1} : ''KW'' ''{1}'';' format: { each }) ] ]).
	self assert: (grammar tokensOf: 'KW400') first printString equals: '[@0,0:4=''KW400'',<402>,1:0]'
]

{ #category : 'tests' }
AntlrLexerTest >> testManyStates [
	"More than 65,535 states."

	| grammar names tokens |
	names := (1 to: 1024) collect: [ :each | 'T_' , (each printPaddedWith: $0 to: 6) , (String new: 70 withAll: $_) ].
	grammar := AntlrGrammar fromString: (String streamContents: [ :stream |
				            stream << 'lexer grammar L; WS: [ \t\r\n]+ -> skip;'.
				            names do: [ :each | stream << (' {1} : ''{1}'';' format: { each }) ] ]).
	tokens := grammar tokensOf: (String lf join: names).
	self assert: (tokens allButLast collect: [ :each | each text ]) equals: names.
	self assert: grammar lexer network states size > 65535
]

{ #category : 'tests' }
AntlrLexerTest >> testModeWithoutReturn [

	self
		assert: (self lex: 'aba' with: 'lexer grammar L; A : ''a'' ; B : ''b'' -> mode(M) ; mode M; C : [a] ;')
		equals: '''a'':a ''b'':b C:a'
]

{ #category : 'tests' }
AntlrLexerTest >> testModes [

	self
		assert: (self
				 lex: 'a"a"a'
				 with: 'lexer grammar L; A : [a] ; OPEN : ''"'' -> pushMode(Q) ; mode Q; CHAR : [a] ; CLOSE : ''"'' -> popMode, type(OPEN) ;')
		equals: 'A:a OPEN:" CHAR:a OPEN:" A:a'
]

{ #category : 'tests' }
AntlrLexerTest >> testMore [

	self
		assert: (self
				 lex: '"ab"'
				 with: 'lexer grammar L; OPEN : ''"'' -> more, mode(S) ; mode S; TEXT : ''"'' -> mode(DEFAULT_MODE) ; CHAR : . -> more ;')
		equals: 'TEXT:"ab"'
]

{ #category : 'tests' }
AntlrLexerTest >> testNonGreedyLoop [

	self assert: (self lex: '<a><b>' with: 'lexer grammar L; T : ''<'' .*? ''>'' ;') equals: 'T:<a> T:<b>'
]

{ #category : 'tests' }
AntlrLexerTest >> testNonGreedyOption [

	self assert: (self lex: 'ab' with: 'lexer grammar L; A : ''a'' ''b''?? ; B : ''b'' ;') equals: 'A:a ''b'':b'
]

{ #category : 'tests' }
AntlrLexerTest >> testPlaces [

	| grammar tokens |
	grammar := AntlrGrammar fromString: 'lexer grammar L; A : [a]+ ; NL : [\r\n]+ ;'.
	tokens := grammar tokensOf: ('aa{1}{2}a' format: {
				           String crlf.
				           String lf }).
	self assert: (tokens collect: [ :each | each line -> each column ]) equals: {
			(1 -> 0).
			(1 -> 2).
			(3 -> 0).
			(3 -> 1) }.
	self assert: (tokens collect: [ :each | each start -> each stop ]) equals: {
			(1 -> 2).
			(3 -> 5).
			(6 -> 6).
			(7 -> 6) }
]

{ #category : 'tests' }
AntlrLexerTest >> testPopModeWithoutPushMode [

	| grammar |
	grammar := AntlrGrammar fromString: 'lexer grammar L; A : [a] -> popMode ;'.
	self should: [ grammar tokensOf: 'a' ] raise: AntlrRunError
]

{ #category : 'tests' }
AntlrLexerTest >> testStatesAreKept [
	"What one text taught is there for the next one."

	| grammar count |
	grammar := AntlrGrammar fromString: 'lexer grammar L; IF : ''if'' ; ID : [a-z]+ ;'.
	grammar tokensOf: 'iffy'.
	count := grammar lexerAutomaton stateCount.
	grammar tokensOf: 'iffy'.
	self assert: grammar lexerAutomaton stateCount equals: count.
	self deny: count equals: 0
]
