"
I check that each rule has one definition and that each name a rule uses has one.
"
Class {
	#name : 'AntlrReferenceChecker',
	#superclass : 'AntlrNodeVisitor',
	#instVars : [
		'grammar',
		'log',
		'rule',
		'rules'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'checking' }
AntlrReferenceChecker >> checkCall: aNode [

	(rule isLexerRule and: [ aNode name first isLowercase ]) ifTrue: [
			^ log error: 160 at: aNode token message: ('the lexer rule {1} cannot use the parser rule {2}' format: {
						   rule name.
						   aNode name }) ].
	(rules includesKey: aNode name) ifFalse: [
		log error: 56 at: aNode token message: ('there is no rule {1}' format: { aNode name }) ]
]

{ #category : 'checking' }
AntlrReferenceChecker >> collectRules [

	rules := Dictionary new.
	grammar rules do: [ :each |
			rules
				at: each name
				ifPresent: [ :first |
						log error: 51 at: each token message: ('the rule {1} is defined twice, the first time in line {2}' format: {
									 each name.
									 first line }) ]
				ifAbsent: [ rules at: each name put: each ] ]
]

{ #category : 'accessing' }
AntlrReferenceChecker >> log: aLog [

	log := aLog
]

{ #category : 'visiting' }
AntlrReferenceChecker >> visitGrammar: aGrammar [

	grammar := aGrammar.
	self collectRules.
	super visitGrammar: aGrammar
]

{ #category : 'visiting' }
AntlrReferenceChecker >> visitRule: aRule [

	rule := aRule.
	super visitRule: aRule
]

{ #category : 'visiting' }
AntlrReferenceChecker >> visitRuleCall: aCall [

	self checkCall: aCall
]

{ #category : 'visiting' }
AntlrReferenceChecker >> visitToken: aToken [
	"In a parser, a token without a rule is a warning that comes later."

	(aToken name = 'EOF' or: [ grammar isLexer not ]) ifFalse: [ self checkCall: aToken ]
]
