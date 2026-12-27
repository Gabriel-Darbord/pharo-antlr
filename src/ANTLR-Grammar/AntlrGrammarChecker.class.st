"
I check what the syntax of a grammar cannot say: which kind of rule may be where, options, labels, commands.
"
Class {
	#name : 'AntlrGrammarChecker',
	#superclass : 'AntlrNodeVisitor',
	#instVars : [
		'grammar',
		'log',
		'rule',
		'isCaseInsensitive',
		'altLabelRules',
		'ruleLabels'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'accessing' }
AntlrGrammarChecker class >> reservedNames [
	"Answer the names that no rule, token, mode or channel can have."

	^ #( 'HIDDEN' 'DEFAULT_TOKEN_CHANNEL' 'DEFAULT_MODE' 'SKIP' 'MORE' 'EOF' 'MAX_CHAR_VALUE' 'MIN_CHAR_VALUE' )
]

{ #category : 'checking' }
AntlrGrammarChecker >> checkAlternativeLabel: aToken [

	| owner |
	(grammar includesRuleNamed: aToken text uncapitalized) ifTrue: [
			self
				error: 124
				at: aToken
				message: 'the label {1} has the name of a rule'
				with: { aToken text } ].
	owner := altLabelRules at: aToken text ifAbsentPut: [ rule name ].
	owner = rule name ifFalse: [
			self
				error: 123
				at: aToken
				message: 'the label {1} is already in the rule {2}'
				with: {
						aToken text.
						owner } ]
]

{ #category : 'checking' }
AntlrGrammarChecker >> checkAlternativeLabels [

	| labels |
	labels := rule alternatives collect: [ :each | each label ] thenSelect: [ :each | each isNotNil ].
	(labels isEmpty or: [ labels size = rule alternatives size ]) ifFalse: [
			self
				error: 122
				at: rule token
				message: 'either all the alternatives of the rule {1} have a label or none has'
				with: { rule name } ].
	labels do: [ :each | self checkAlternativeLabel: each ]
]

{ #category : 'checking' }
AntlrGrammarChecker >> checkArgumentsOf: aCall [

	| called |
	called := grammar ruleNamed: aCall name ifAbsent: [ ^ self ].
	(aCall arguments isNotNil and: [ called arguments isNil ]) ifTrue: [
			self
				error: 80
				at: aCall token
				message: 'the rule {1} takes no arguments'
				with: { aCall name } ].
	(aCall arguments isNil and: [ called arguments isNotNil ]) ifTrue: [
			self
				error: 79
				at: aCall token
				message: 'the rule {1} needs its arguments'
				with: { aCall name } ]
]

{ #category : 'checking' }
AntlrGrammarChecker >> checkCaseInsensitive: aToken [

	(#( 'true' 'false' ) includes: aToken text) ifFalse: [
			^ self
				  warning: 84
				  at: aToken
				  message: 'caseInsensitive is true or false, not {1}'
				  with: { aToken text } ].
	(rule isNotNil and: [ isCaseInsensitive = (aToken text = 'true') ]) ifTrue: [
			self
				warning: 187
				at: aToken
				message: 'the grammar already says caseInsensitive={1}'
				with: { aToken text } ]
]

{ #category : 'checking' }
AntlrGrammarChecker >> checkChannels [

	(grammar isLexer or: [ grammar channelsToken isNil ]) ifTrue: [ ^ self ].
	grammar isParser
		ifTrue: [
				self
					error: 163
					at: grammar channelsToken
					message: 'a parser grammar cannot declare channels'
					with: #(  ) ]
		ifFalse: [
				self
					error: 164
					at: grammar channelsToken
					message: 'a combined grammar cannot declare channels: put its lexer rules into a lexer grammar'
					with: #(  ) ]
]

{ #category : 'checking' }
AntlrGrammarChecker >> checkKindOf: aLabel [

	| first |
	first := ruleLabels at: aLabel label text ifAbsentPut: [ aLabel ].
	(first namesTheSameAs: aLabel) ifFalse: [
			self
				error: 75
				at: aLabel label
				message: 'the label {1} names something of another kind in line {2}'
				with: {
						aLabel label text.
						first label line } ]
]

{ #category : 'checking' }
AntlrGrammarChecker >> checkKindOfRule [

	(grammar isLexer and: [ rule isLexerRule not ]) ifTrue: [
			self
				error: 53
				at: rule token
				message: 'a lexer grammar cannot have the parser rule {1}'
				with: { rule name } ].
	(grammar isParser and: [ rule isLexerRule ]) ifTrue: [
			self
				error: 52
				at: rule token
				message: 'a parser grammar cannot have the lexer rule {1}'
				with: { rule name } ].
	(self class reservedNames includes: rule name) ifTrue: [
			self
				error: 159
				at: rule token
				message: 'the name {1} is reserved'
				with: { rule name } ]
]

{ #category : 'checking' }
AntlrGrammarChecker >> checkLabelName: aToken [

	(grammar includesRuleNamed: aToken text) ifFalse: [ ^ self ].
	aToken text first isUppercase
		ifTrue: [
				self
					error: 70
					at: aToken
					message: 'the label {1} has the name of a token'
					with: { aToken text } ]
		ifFalse: [
				self
					error: 69
					at: aToken
					message: 'the label {1} has the name of a rule'
					with: { aToken text } ]
]

{ #category : 'checking' }
AntlrGrammarChecker >> checkModes [

	grammar modeTokens keysAndValuesDo: [ :name :token |
			grammar isLexer
				ifFalse: [
						self
							error: 120
							at: token
							message: 'only a lexer grammar has modes, and {1} is one'
							with: { name } ]
				ifTrue: [
						(grammar rules anySatisfy: [ :each | each modeName = name and: [ each isFragment not ] ]) ifFalse: [
								self
									error: 145
									at: token
									message: 'the mode {1} needs a rule that is not a fragment'
									with: { name } ] ] ]
]

{ #category : 'checking' }
AntlrGrammarChecker >> checkOptions: aDictionary allowed: names [

	aDictionary keysAndValuesDo: [ :name :value |
			(names includes: name) ifFalse: [
					self
						warning: 83
						at: value
						message: 'the option {1} has no effect here'
						with: { name } ].
			name = 'caseInsensitive' ifTrue: [ self checkCaseInsensitive: value ] ]
]

{ #category : 'checking' }
AntlrGrammarChecker >> checkOptionsOf: anElement allowed: names [

	anElement options keysAndValuesDo: [ :name :value |
			name = 'assoc'
				ifTrue: [
						self
							warning: 157
							at: value
							message: 'assoc has no effect here: put it at the beginning of the alternative'
							with: #(  ) ]
				ifFalse: [
						((names includes: name) or: [ value text = name ]) ifFalse: [
								self
									warning: 83
									at: value
									message: 'the option {1} has no effect here'
									with: { name } ] ] ]
]

{ #category : 'checking' }
AntlrGrammarChecker >> checkPlaceOf: anAlternative [

	(rule alternatives size = 1 and: [ rule alternatives first == anAlternative ]) ifFalse: [
			self
				error: 133
				at: anAlternative commands first token
				message: 'the commands of the lexer rule {1} must stand at the end of its only alternative'
				with: { rule name } ].
	rule isFragment ifTrue: [ self warnAboutFragmentAt: anAlternative commands first token ]
]

{ #category : 'checking' }
AntlrGrammarChecker >> checkRuleCount [

	grammar rules ifEmpty: [
			self
				error: 99
				at: grammar token
				message: 'the grammar {1} has no rules'
				with: { grammar name } ]
]

{ #category : 'checking' }
AntlrGrammarChecker >> checkTokenNames [

	grammar tokenNames reject: [ :each | each text first isUppercase ] thenDo: [ :each |
			self
				error: 60
				at: each
				message: 'the token {1} must begin with an uppercase letter'
				with: { each text } ]
]

{ #category : 'reporting' }
AntlrGrammarChecker >> error: aCode at: aToken message: aString with: anArray [

	log error: aCode at: aToken message: (aString format: anArray)
]

{ #category : 'checking' }
AntlrGrammarChecker >> grammarOptions [

	^ #( 'superClass' 'contextSuperClass' 'TokenLabelType' 'tokenVocab' 'language' 'accessLevel' 'exportMacro' 'caseInsensitive' )
]

{ #category : 'accessing' }
AntlrGrammarChecker >> log: aLog [

	log := aLog
]

{ #category : 'visiting' }
AntlrGrammarChecker >> visitAction: anAction [

	rule isFragment ifTrue: [ self warnAboutFragmentAt: anAction token ]
]

{ #category : 'visiting' }
AntlrGrammarChecker >> visitAlternative: anAlternative [
	"Alternatives with labels have a tree node each, so each has its own fields."

	anAlternative commands ifNotEmpty: [ :commands | self checkPlaceOf: anAlternative ].
	anAlternative label ifNotNil: [ ruleLabels := Dictionary new ].
	super visitAlternative: anAlternative
]

{ #category : 'visiting' }
AntlrGrammarChecker >> visitGrammar: aGrammar [

	grammar := aGrammar.
	altLabelRules := Dictionary new.
	isCaseInsensitive := false.
	self
		checkRuleCount;
		checkChannels;
		checkModes;
		checkTokenNames.
	self checkOptions: grammar options allowed: self grammarOptions.
	isCaseInsensitive := (grammar optionNamed: 'caseInsensitive') = 'true'.
	super visitGrammar: aGrammar
]

{ #category : 'visiting' }
AntlrGrammarChecker >> visitLabel: aLabel [

	aLabel element canHaveLabel ifFalse: [
			self
				error: 130
				at: aLabel label
				message: 'the label {1} stands before a group, which is no single element'
				with: { aLabel label text } ].
	self checkLabelName: aLabel label.
	self checkKindOf: aLabel.
	super visitLabel: aLabel
]

{ #category : 'visiting' }
AntlrGrammarChecker >> visitLiteral: aLiteral [

	aLiteral text = '''''' ifTrue: [
			self
				error: 174
				at: aLiteral token
				message: 'a literal cannot be empty'
				with: #(  ) ].
	self checkOptionsOf: aLiteral allowed: #(  )
]

{ #category : 'visiting' }
AntlrGrammarChecker >> visitPredicate: aPredicate [

	self checkOptionsOf: aPredicate allowed: #( 'fail' )
]

{ #category : 'visiting' }
AntlrGrammarChecker >> visitRule: aRule [

	rule := aRule.
	ruleLabels := Dictionary new.
	self checkKindOfRule.
	self checkOptions: rule options allowed: (rule isLexerRule
			 ifTrue: [ #( 'caseInsensitive' ) ]
			 ifFalse: [ #(  ) ]).
	self checkAlternativeLabels.
	super visitRule: aRule.
	rule := nil
]

{ #category : 'visiting' }
AntlrGrammarChecker >> visitRuleCall: aCall [

	self checkOptionsOf: aCall allowed: #(  ).
	self checkArgumentsOf: aCall
]

{ #category : 'visiting' }
AntlrGrammarChecker >> visitToken: aToken [

	self checkOptionsOf: aToken allowed: #(  )
]

{ #category : 'checking' }
AntlrGrammarChecker >> warnAboutFragmentAt: aToken [

	self
		warning: 158
		at: aToken
		message: 'the action or command of the fragment {1} never runs'
		with: { rule name }
]

{ #category : 'reporting' }
AntlrGrammarChecker >> warning: aCode at: aToken message: aString with: anArray [

	log warning: aCode at: aToken message: (aString format: anArray)
]
