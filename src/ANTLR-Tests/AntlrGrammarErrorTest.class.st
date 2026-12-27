"
I check what a wrong grammar is told. The numbers, the lines and the columns are those of the ANTLR 4.13.2 tool. The sentences are ours.
"
Class {
	#name : 'AntlrGrammarErrorTest',
	#superclass : 'AntlrTestCase',
	#category : 'ANTLR-Tests-Grammar',
	#package : 'ANTLR-Tests',
	#tag : 'Grammar'
}

{ #category : 'tests' }
AntlrGrammarErrorTest >> testActionNameBehindColon [
	"To go back to s would read it for ever."

	self
		assert: (self problemsOf: 'grammar Behind; s : @ ; A : ''a'' ;')
		equals: 'error(50): Behind.g4:1:20: @ is not expected here: an element, | or ; should follow'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testActionNameInsideRule [
	"No other rule begins before the @, so there is none to go back to."

	self
		assert: (self problemsOf: 'grammar Inside; s : A @ b ; A : ''a'' ;')
		equals: 'error(50): Inside.g4:1:22: @ is not expected here: an element, | or ; should follow'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testAltLabelRepeated [

	self
		assert: (self problemsOf: 'grammar AltLabelRepeated;
a : A # One ;
b : A # One ;
A : [a] ;')
		equals: 'error(123): AltLabelRepeated.g4:3:8: the label One is already in the rule a'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testAltLabelRule [

	self
		assert: (self problemsOf: 'grammar AltLabelRule;
a : A # B ;
b : A ;
A : [a] ;')
		equals: 'error(124): AltLabelRule.g4:2:8: the label B has the name of a rule'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testAltLabels [

	self
		assert: (self problemsOf: 'grammar AltLabels;
a : A # One | A A ;
A : [a] ;')
		equals: 'error(122): AltLabels.g4:2:0: either all the alternatives of the rule a have a label or none has'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testBadEscape [

	self
		assert: (self problemsOf: 'lexer grammar BadEscape;
A : [\p{Nothing}] ;')
		equals: 'error(156): BadEscape.g4:2:4: there is no escape sequence \p{Nothing}'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testBadEscape2 [

	self
		assert: (self problemsOf: 'lexer grammar BadEscape2;
A : ''a\q'' ;')
		equals: 'error(156): BadEscape2.g4:2:6: \q is not a valid escape sequence'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testCommandArgument [

	self
		assert: (self problemsOf: 'lexer grammar CommandArgument;
A : [a] -> type ;')
		equals: 'error(150): CommandArgument.g4:2:11: the command type needs an argument'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testCommandNoArgument [

	self
		assert: (self problemsOf: 'lexer grammar CommandNoArgument;
A : [a] -> skip(A) ;')
		equals: 'error(151): CommandNoArgument.g4:2:11: the command skip takes no argument'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testEmptyLoop [

	self
		assert: (self problemsOf: 'grammar EmptyLoop;
a : (A?)* ;
A : [a] ;')
		equals: 'error(153): EmptyLoop.g4:2:0: a loop in the rule a can match nothing, so it would not end'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testEmptyRange [

	self
		assert: (self problemsOf: 'lexer grammar EmptyRange;
A : [z-a] ;')
		equals: 'error(174): EmptyRange.g4:2:4: the range ''z''..''a'' is empty: its first character comes after its last one
error(174): EmptyRange.g4:2:4: a set of characters cannot be empty'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testEmptySet [

	self
		assert: (self problemsOf: 'lexer grammar EmptySet;
A : [] ;')
		equals: 'error(174): EmptySet.g4:2:4: a set of characters cannot be empty'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testEmptyString [

	self
		assert: (self problemsOf: 'grammar EmptyString;
a : '''' ;')
		equals: 'error(174): EmptyString.g4:1:8: a literal cannot be empty'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testEmptyToken [

	self
		assert: (self problemsOf: 'lexer grammar EmptyToken;
A : [a]* ;')
		equals: 'warning(146): EmptyToken.g4:2:0: the rule A can match nothing, and the lexer would then stay where it is'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testEndsBehindBrace [

	#( 'grammar X; s : {' '1:15: the code that begins here has no closing }' 'grammar X; s @init {' '1:19: the code that begins here has no closing }'
	   'grammar X; s [' '1:13: the code that begins here has no closing ]' ) pairsDo: [ :text :expected |
			self
				should: [ AntlrGrammar fromString: text ]
				raise: AntlrGrammarError
				whoseDescriptionIncludes: expected
				description: text ]
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testEscapeAboveUnicode [

	self
		assert: (self problemsOf: 'grammar AboveUnicode; s : ''a\u{110000}'' ; A : ''\u{10FFFF}'' ;')
		equals: 'error(156): AboveUnicode.g4:1:28: \u{110000} is not a valid escape sequence'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testFragmentCommand [

	self
		assert: (self problemsOf: 'lexer grammar FragmentCommand;
fragment A : [a] -> skip ;
B : A ;')
		equals: 'warning(158): FragmentCommand.g4:2:20: the action or command of the fragment A never runs'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testFragmentInParser [

	self
		assert: (self problemsOf: 'grammar FragmentInParser;
a : A ;
fragment A : [a] ;')
		equals: 'warning(125): FragmentInParser.g4:2:4: no lexer rule makes the token A'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testImplicitToken [

	self
		assert: (self problemsOf: 'grammar ImplicitToken;
a : B ;
A : [a] ;')
		equals: 'warning(125): ImplicitToken.g4:2:4: no lexer rule makes the token B'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testImportMissing [

	self
		assert: (self problemsOf: 'grammar ImportMissing;
import Absent;
a : A ;
A : [a] ;')
		equals: 'error(110): ImportMissing.g4:2:7: no grammar Absent is found to import'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testLabelConflict [

	self
		assert: (self problemsOf: 'grammar LabelConflict;
a : a=A ;
A : [a] ;')
		equals: 'error(69): LabelConflict.g4:2:4: the label a has the name of a rule'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testLabelTypes [

	self
		assert: (self problemsOf: 'grammar LabelTypes;
a : x=A x+=A ;
A : [a] ;')
		equals: 'error(75): LabelTypes.g4:2:8: the label x names something of another kind in line 2'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testLeftCycle [

	self
		assert: (self problemsOf: 'grammar LeftCycle;
a : b A ;
b : a A | A ;
A : [a] ;')
		equals: 'error(119): LeftCycle.g4:2:0: the rule a can begin by calling itself through others, which no parser can follow: a > b > a'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testLineEnds [
	"A place is the same whatever ends the lines."

	{
		String lf.
		String cr.
		String crlf } do: [ :lineEnd |
			self
				assert: (self problemsOf: (lineEnd join: #( 'grammar Ends;' 'a : A ;' 'A : [a] ;' '  b : c ;' )))
				equals: 'error(56): Ends.g4:4:6: there is no rule c' ]
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testLiteralInParser [

	self
		assert: (self problemsOf: 'parser grammar LiteralInParser;
a : ''x'' ;')
		equals: 'error(126): LiteralInParser.g4:2:4: no lexer rule makes a token for the literal ''x'''
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testModeInCombined [

	self
		assert: (self problemsOf: 'grammar ModeInCombined;
a : A ;
A : [a] ;
mode M;
B : [b] ;')
		equals: 'error(120): ModeInCombined.g4:4:5: only a lexer grammar has modes, and M is one'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testNoName [

	#( '' 'error(50): 1:0: the grammar ends where grammar should follow'
	   '// nothing' 'error(50): 1:10: the grammar ends where grammar should follow'
	   'grammar' 'error(50): 1:7: the grammar ends where a name should follow'
	   'grammar ;' 'error(50): 1:8: ; is not expected here: a name should follow'
	   's : A ;' 'error(50): 1:0: s is not expected here: grammar should follow' ) pairsDo: [ :text :expected |
			self
				should: [ AntlrGrammar fromString: text ]
				raise: AntlrGrammarError
				whoseDescriptionIncludes: expected
				description: text ]
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testNoPrimary [

	self
		assert: (self problemsOf: 'grammar NoPrimary;
e : e A ;
A : [a] ;')
		equals: 'error(147): NoPrimary.g4:2:0: every alternative of the rule e begins by calling the rule: one must not'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testNoRules [

	self
		assert: (self problemsOf: 'grammar NoRules;')
		equals: 'error(99): NoRules.g4:1:8: the grammar NoRules has no rules'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testNotParserRule [

	self
		assert: (self problemsOf: 'grammar NotParserRule;
a : ~b ;
b : A ;
A : [a] ;')
		equals: 'error(50): NotParserRule.g4:2:5: b is not expected here: a token, a literal or a set of characters should follow'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testOptionInRule [

	self
		assert: (self problemsOf: 'grammar OptionInRule;
options { nothing = 3; }
a : A ;
A : [a] ;')
		equals: 'warning(83): OptionInRule.g4:2:20: the option nothing has no effect here'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testOverlapSet [

	self
		assert: (self problemsOf: 'lexer grammar OverlapSet;
A : [aa-c] ;')
		equals: 'warning(180): OverlapSet.g4:2:4: ''a''..''c'' is more than once in the set'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testParserRuleInLexer [

	self
		assert: (self problemsOf: 'lexer grammar ParserRuleInLexer;
A : [a] ;
b : A ;')
		equals: 'error(53): ParserRuleInLexer.g4:3:0: a lexer grammar cannot have the parser rule b'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testRepeatedCommand [

	self
		assert: (self problemsOf: 'lexer grammar RepeatedCommand;
A : [a] -> skip, skip ;')
		equals: 'warning(178): RepeatedCommand.g4:2:17: the command skip is here twice'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testRepeatedMode [

	self
		assert: (self problemsOf: 'lexer grammar RepeatedMode;
A : [a] ;
mode M;
fragment B : [b] ;')
		equals: 'error(145): RepeatedMode.g4:3:5: the mode M needs a rule that is not a fragment'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testRepeatedRule [

	self
		assert: (self problemsOf: 'grammar RepeatedRule;
a : A ;
a : A ;
A : [a] ;')
		equals: 'error(51): RepeatedRule.g4:3:0: the rule a is defined twice, the first time in line 2'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testRepeatedTokens [

	self
		assert: (self problemsOf: 'grammar RepeatedTokens;
tokens { X, X }
a : X ;')
		equals: 'warning(108): RepeatedTokens.g4:2:12: the token X is already defined'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testReservedRule [

	self
		assert: (self problemsOf: 'grammar ReservedRule;
rule : A ;
A : [a] ;')
		equals: ''
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testReservedToken [

	self
		assert: (self problemsOf: 'lexer grammar ReservedToken;
EOF : [a] ;')
		equals: 'error(159): ReservedToken.g4:2:0: the name EOF is reserved'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testStray [

	self
		assert: (self problemsOf: 'grammar Stray;
a : A ¤ ;
A : [a] ;')
		equals: 'error(50): Stray.g4:2:6: the character ''¤'' has no meaning here'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testTwoTokens [

	self
		assert: (self problemsOf: 'grammar TwoTokens;
options { tokenVocab = A; tokenVocab = B; }
a : X ;')
		equals: 'error(114): TwoTokens.g4:2:39: no grammar B is found to take the tokens from
warning(125): TwoTokens.g4:3:4: no lexer rule makes the token X'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testUnclosedBlock [

	self
		assert: (self problemsOf: 'grammar UnclosedBlock;
a : ( A ;
A : [a] ;')
		equals: 'error(50): UnclosedBlock.g4:2:8: ; is not expected here: ) should follow'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testUnclosedComment [

	self
		assert: (self problemsOf: 'grammar UnclosedComment;
a : A ;
/* never')
		equals: 'error(50): UnclosedComment.g4:3:0: this comment has no end'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testUnclosedString [

	self
		assert: (self problemsOf: 'grammar UnclosedString;
a : ''x ;
b : A ;')
		equals: 'error(152): UnclosedString.g4:2:4: this literal has no closing quote
error(50): UnclosedString.g4:2:0: the rule a has no semicolon at its end'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testUndefinedInLexer [

	self
		assert: (self problemsOf: 'lexer grammar UndefinedInLexer;
A : B ;')
		equals: 'error(56): UndefinedInLexer.g4:2:4: there is no rule B'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testUndefinedRule [

	self
		assert: (self problemsOf: 'grammar UndefinedRule;
a : A b ;
A : [a] ;')
		equals: 'error(56): UndefinedRule.g4:2:6: there is no rule b'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testUnexpectedCode [
	"Only the first line of the code is in the sentence."

	self
		assert: (self problemsOf: 'grammar Code; {one
two} s : A ; A : ''a'' ;')
		equals: 'error(50): Code.g4:1:14: {one ... is not expected here: a rule should follow'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testUnknownChannel [

	self
		assert: (self problemsOf: 'lexer grammar UnknownChannel;
A : [a] -> channel(C) ;')
		equals: 'error(177): UnknownChannel.g4:2:19: there is no channel C'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testUnknownCommand [

	self
		assert: (self problemsOf: 'lexer grammar UnknownCommand;
A : [a] -> jump ;')
		equals: 'error(149): UnknownCommand.g4:2:11: there is no command jump'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testUnknownMode [

	self
		assert: (self problemsOf: 'lexer grammar UnknownMode;
A : [a] -> pushMode(M) ;')
		equals: 'error(176): UnknownMode.g4:2:20: there is no mode M'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testUnreachable [

	self
		assert: (self problemsOf: 'lexer grammar Unreachable;
A : ''x'' ;
B : ''x'' ;')
		equals: 'warning(184): Unreachable.g4:3:0: the rule B never matches ''x'': the rule A comes first'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testVocabMissing [

	self
		assert: (self problemsOf: 'parser grammar VocabMissing;
options { tokenVocab = Absent; }
a : A ;')
		equals: 'error(114): VocabMissing.g4:2:23: no grammar Absent is found to take the tokens from
warning(125): VocabMissing.g4:3:4: no lexer rule makes the token A'
]

{ #category : 'tests' }
AntlrGrammarErrorTest >> testWrongEnd [

	self
		assert: (self problemsOf: 'grammar WrongEnd;
a : A 
A : [a] ;')
		equals: 'error(50): WrongEnd.g4:2:0: the rule a has no semicolon at its end'
]
