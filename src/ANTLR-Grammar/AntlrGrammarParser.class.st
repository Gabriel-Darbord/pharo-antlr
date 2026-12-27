"
I read a grammar file and answer its tree, an AntlrGrammarNode.

	AntlrGrammarParser parse: 'grammar G; a : B+ ;'

After a syntax error I go on at the next rule, so that one reading reports several errors.

Internal representation
	tokens: the tokens of the file
	position: the index of the token to read next
	log: where I report problems
	sourceName: the name of the file, for the messages
	source: the text of the file
"
Class {
	#name : 'AntlrGrammarParser',
	#superclass : 'Object',
	#instVars : [
		'tokens',
		'position',
		'log',
		'sourceName',
		'source'
	],
	#category : 'ANTLR-Grammar-Reading',
	#package : 'ANTLR-Grammar',
	#tag : 'Reading'
}

{ #category : 'parsing' }
AntlrGrammarParser class >> parse: aString [
	"Answer the tree of a grammar. Signal an AntlrGrammarError when it cannot be read."

	| log tree |
	log := AntlrProblemLog new.
	tree := self parse: aString named: nil log: log.
	log signalErrors.
	^ tree
]

{ #category : 'parsing' }
AntlrGrammarParser class >> parse: aString named: aName log: aLog [
	"Answer the tree of what could be read, and add the problems to aLog."

	| scanner |
	scanner := AntlrGrammarScanner on: aString named: aName log: aLog.
	^ (self new
		   setSource: aString
		   tokens: scanner scanTokens
		   name: aName
		   log: aLog;
		   yourself) parseGrammar
]

{ #category : 'reading tokens' }
AntlrGrammarParser >> accept: aType [
	"Read the current token when it has this type. Answer whether it has."

	(self isAt: aType) ifFalse: [ ^ false ].
	self next.
	^ true
]

{ #category : 'reading tokens' }
AntlrGrammarParser >> current [

	^ tokens at: position
]

{ #category : 'errors' }
AntlrGrammarParser >> currentSource [
	"Answer the current token as it is written. Code can be long, so answer its first line only."

	| lines |
	lines := (source copyFrom: self current start to: self current stop) lines.
	^ lines size > 1
		  ifTrue: [ lines first trimRight , ' ...' ]
		  ifFalse: [ lines first ]
]

{ #category : 'errors' }
AntlrGrammarParser >> describe: aType [

	^ aType
		  caseOf: {
				  ([ #action ] -> [ 'code between braces' ]).
				  ([ #arguments ] -> [ 'declarations between brackets' ]).
				  ([ #string ] -> [ 'a literal' ]) }
		  otherwise: [ aType asString ]
]

{ #category : 'reading tokens' }
AntlrGrammarParser >> expect: aType [

	(self isAt: aType) ifTrue: [ ^ self next ].
	self unexpected: (self describe: aType)
]

{ #category : 'parsing - rules' }
AntlrGrammarParser >> expectEndOf: aRule [

	(self accept: #';') ifTrue: [ ^ self ].
	(#( #':' #eof #returns #locals #catch #finally #@ #mode ) includes: self current type) ifFalse: [
		self unexpected: 'an element, | or ;' ].
	self reportMissingSemicolonOf: aRule
]

{ #category : 'reading tokens' }
AntlrGrammarParser >> isAt: aType [

	^ self current type = aType
]

{ #category : 'parsing - elements' }
AntlrGrammarParser >> isAtElement [

	^ #( #ruleName #tokenName #string #characterSet #action #predicate #'(' #'.' #~ ) includes: self current type
]

{ #category : 'parsing - elements' }
AntlrGrammarParser >> isAtLabel [

	^ (#( #ruleName #tokenName ) includes: self current type) and: [ #( #= #'+=' ) includes: (tokens at: position + 1) type ]
]

{ #category : 'parsing - grammar' }
AntlrGrammarParser >> isAtPrequel [

	^ #( #options #tokens #channels #import #@ ) includes: self current type
]

{ #category : 'parsing - alternatives' }
AntlrGrammarParser >> newAlternative [

	^ AntlrAlternativeNode new
		  token: self current;
		  yourself
]

{ #category : 'parsing - rules' }
AntlrGrammarParser >> newRule [

	| token |
	token := self next.
	^ AntlrRuleNode new
		  token: token;
		  name: token text;
		  sourceName: sourceName;
		  yourself
]

{ #category : 'reading tokens' }
AntlrGrammarParser >> next [
	"Answer the current token and go to the one after it. The end of the file stays where it is."

	| token |
	token := self current.
	position < tokens size ifTrue: [ position := position + 1 ].
	^ token
]

{ #category : 'parsing - grammar' }
AntlrGrammarParser >> parseAction [

	| token |
	token := self expect: #action.
	^ AntlrActionNode new
		  token: token;
		  text: token text;
		  yourself
]

{ #category : 'parsing - elements' }
AntlrGrammarParser >> parseActionElement [

	| token element |
	token := self next.
	element := token type = #predicate
		           ifTrue: [ AntlrPredicateNode new ]
		           ifFalse: [ AntlrActionNode new ].
	element
		token: token;
		text: token text.
	self parseElementOptionsOf: element.
	^ element
]

{ #category : 'parsing - grammar' }
AntlrGrammarParser >> parseActionName [

	^ ((self isAt: #lexer) or: [ self isAt: #parser ])
		  ifTrue: [ self next text ]
		  ifFalse: [ self parseIdentifier text ]
]

{ #category : 'parsing - alternatives' }
AntlrGrammarParser >> parseAlternative [

	| alternative |
	alternative := self newAlternative.
	self parseElementOptionsOf: alternative.
	self parseElementsOf: alternative inLexer: false.
	^ alternative
]

{ #category : 'parsing - rules' }
AntlrGrammarParser >> parseAlternativesOf: aBlockNode with: aBlock [

	[
		aBlockNode alternatives add: aBlock value.
		self accept: #| ] whileTrue
]

{ #category : 'parsing - elements' }
AntlrGrammarParser >> parseAtomInLexer: aBoolean [

	| token |
	token := self current.
	token type = #'(' ifTrue: [ ^ self parseGroupInLexer: aBoolean ].
	token type = #~ ifTrue: [ ^ self parseInvertedSet ].
	token type = #ruleName ifTrue: [ ^ self parseRuleCall ].
	token type = #'.' ifTrue: [
			| node |
			node := AntlrWildcardNode new.
			node token: self next.
			self parseElementOptionsOf: node.
			^ node ].
	^ self parseSetElement
]

{ #category : 'parsing - alternatives' }
AntlrGrammarParser >> parseCommand [

	| command |
	command := AntlrCommandNode new.
	command token: self current.
	command name: ((self isAt: #mode)
			 ifTrue: [ self next text ]
			 ifFalse: [ self parseIdentifier text ]).
	(self accept: #'(') ifTrue: [
			command argument: ((self isAt: #integer)
					 ifTrue: [ self next ]
					 ifFalse: [ self parseIdentifier ]).
			self expect: #')' ].
	^ command
]

{ #category : 'parsing - elements' }
AntlrGrammarParser >> parseElementInLexer: aBoolean [

	| element token |
	token := self current.
	(#( #action #predicate ) includes: token type) ifTrue: [ ^ self parseActionElement ].
	element := self isAtLabel
		           ifTrue: [
				           aBoolean ifTrue: [
					           log error: 50 at: token message: ('a lexer rule cannot have the label {1}' format: { token text }) ].
				           self parseLabeledElement ]
		           ifFalse: [ self parseAtomInLexer: aBoolean ].
	^ self parseSuffixOf: element from: token
]

{ #category : 'parsing - options' }
AntlrGrammarParser >> parseElementOptionsOf: aNode [
	"Read the options between < and >, if there are any."

	(self accept: #<) ifFalse: [ ^ self ].
	[ self isAt: #> ] whileFalse: [
			| name |
			name := self parseOptionValue.
			aNode options at: name text put: ((self accept: #=)
					 ifTrue: [ self parseOptionValue ]
					 ifFalse: [ name ]).
			(self accept: #,) ifFalse: [ (self isAt: #>) ifFalse: [ self expect: #> ] ] ].
	self next
]

{ #category : 'parsing - alternatives' }
AntlrGrammarParser >> parseElementsOf: anAlternative inLexer: aBoolean [

	[ self isAtElement ] whileTrue: [ anAlternative elements add: (self parseElementInLexer: aBoolean) ]
]

{ #category : 'parsing - grammar' }
AntlrGrammarParser >> parseGrammar [

	| grammar |
	grammar := AntlrGrammarNode new.
	grammar
		sourceName: sourceName;
		token: self current.
	self recoverDuring: [ self parseHeaderOf: grammar ].
	[ self isAtPrequel ] whileTrue: [ self recoverDuring: [ self parsePrequelOf: grammar ] ].
	[ self isAt: #eof ] whileFalse: [ self recoverDuring: [ self parseRuleOrModeOf: grammar ] ].
	^ grammar
]

{ #category : 'parsing - elements' }
AntlrGrammarParser >> parseGroupInLexer: aBoolean [

	| block |
	block := AntlrBlockNode new.
	block token: self next.
	((self isAt: #options) or: [ self isAt: #@ ]) ifTrue: [
			(self isAt: #options) ifTrue: [ self parseOptionsInto: block options ].
			[ self accept: #@ ] whileTrue: [
					self parseIdentifier.
					self parseAction ].
			self expect: #':' ].
	(self isAt: #':') ifTrue: [ self next ].
	self parseAlternativesOf: block with: [
			aBoolean
				ifTrue: [ self parseLexerAlternative ]
				ifFalse: [ self parseAlternative ] ].
	self expect: #')'.
	^ block
]

{ #category : 'parsing - grammar' }
AntlrGrammarParser >> parseHeaderOf: aGrammar [

	aGrammar kind: (((self isAt: #lexer) or: [ self isAt: #parser ])
			 ifTrue: [ self next type ]
			 ifFalse: [ #combined ]).
	self expect: #grammar.
	aGrammar token: self current.
	aGrammar name: self parseIdentifier text.
	self expect: #';'
]

{ #category : 'reading tokens' }
AntlrGrammarParser >> parseIdentifier [

	((self isAt: #ruleName) or: [ self isAt: #tokenName ]) ifTrue: [ ^ self next ].
	self unexpected: 'a name'
]

{ #category : 'parsing - grammar' }
AntlrGrammarParser >> parseImportsOf: aGrammar [

	self next.
	[
		| name |
		name := self parseIdentifier.
		(self accept: #=) ifTrue: [ name := self parseIdentifier ].
		aGrammar imports add: name.
		self accept: #, ] whileTrue.
	self expect: #';'
]

{ #category : 'parsing - elements' }
AntlrGrammarParser >> parseInvertedSet [

	| set |
	set := AntlrSetNode new.
	set
		token: self next;
		isInverted: true.
	(self accept: #'(')
		ifTrue: [
				[
					set elements add: self parseSetElement.
					self accept: #| ] whileTrue.
				self expect: #')' ]
		ifFalse: [ set elements add: self parseSetElement ].
	^ set
]

{ #category : 'parsing - alternatives' }
AntlrGrammarParser >> parseLabeledAlternative [

	| alternative |
	alternative := self parseAlternative.
	(self accept: #'#') ifTrue: [ alternative label: self parseIdentifier ].
	^ alternative
]

{ #category : 'parsing - elements' }
AntlrGrammarParser >> parseLabeledElement [

	| label operator |
	label := self next.
	operator := self next.
	^ AntlrLabelNode new
		  token: operator;
		  label: label;
		  isList: operator type = #'+=';
		  element: (self parseAtomInLexer: false);
		  yourself
]

{ #category : 'parsing - alternatives' }
AntlrGrammarParser >> parseLexerAlternative [

	| alternative |
	alternative := self newAlternative.
	self parseElementsOf: alternative inLexer: true.
	(self accept: #'->') ifTrue: [
			[
				alternative commands add: self parseCommand.
				self accept: #, ] whileTrue ].
	^ alternative
]

{ #category : 'parsing - rules' }
AntlrGrammarParser >> parseLexerRuleIn: aGrammar [

	| rule isFragment |
	isFragment := self accept: #fragment.
	(self isAt: #tokenName) ifFalse: [ self unexpected: 'a rule' ].
	rule := self newRule.
	rule
		isFragment: isFragment;
		modeName: aGrammar modeNames last.
	(self isAt: #options) ifTrue: [ self parseOptionsInto: rule options ].
	rule block: (self parseRuleBlock: [ self parseLexerAlternative ]).
	self expectEndOf: rule.
	^ rule numberActions
]

{ #category : 'parsing - elements' }
AntlrGrammarParser >> parseLiteral [

	| node |
	node := AntlrLiteralNode new.
	node token: (self expect: #string).
	node text: node token text.
	^ node
]

{ #category : 'parsing - grammar' }
AntlrGrammarParser >> parseModeOf: aGrammar [

	| name |
	self next.
	name := self parseIdentifier.
	self expect: #';'.
	aGrammar addMode: name
]

{ #category : 'parsing - grammar' }
AntlrGrammarParser >> parseNamedActionOf: aGrammar [

	| name action |
	self next.
	name := self parseActionName.
	(self accept: #'::') ifTrue: [ name := String streamContents: [ :stream | stream << name << '::' << self parseActionName ] ].
	action := self parseAction.
	aGrammar namedActions at: name put: action
]

{ #category : 'parsing - grammar' }
AntlrGrammarParser >> parseNamesInBraces [
	"The opening brace is part of the first token. As in ANTLR, a comma may follow the last name."

	| names |
	self next.
	names := OrderedCollection new.
	[ self isAt: #'}' ] whileFalse: [
			names add: self parseIdentifier.
			(self accept: #,) ifFalse: [ (self isAt: #'}') ifFalse: [ self expect: #, ] ] ].
	self next.
	^ names
]

{ #category : 'parsing - options' }
AntlrGrammarParser >> parseOptionValue [
	"Answer a token whose text is the value."

	| token |
	(#( #string #integer #action ) includes: self current type) ifTrue: [ ^ self next ].
	token := self parseIdentifier copy.
	[ (self isAt: #'.') or: [ self isAt: #'::' ] ] whileTrue: [ token text: token text , self next text , self parseIdentifier text ].
	^ token
]

{ #category : 'parsing - options' }
AntlrGrammarParser >> parseOptionsInto: aDictionary [

	self next.
	[ self isAt: #'}' ] whileFalse: [
			| name |
			name := self parseIdentifier.
			self expect: #=.
			aDictionary at: name text put: self parseOptionValue.
			self expect: #';' ].
	self next
]

{ #category : 'parsing - rules' }
AntlrGrammarParser >> parseParserRule [

	| rule |
	rule := self newRule.
	(self isAt: #arguments) ifTrue: [ rule arguments: self next text ].
	(self accept: #returns) ifTrue: [ rule returns: (self expect: #arguments) text ].
	(self accept: #throws) ifTrue: [
			[
				self parseOptionValue.
				self accept: #, ] whileTrue ].
	(self accept: #locals) ifTrue: [ rule locals: (self expect: #arguments) text ].
	[ (self isAt: #options) or: [ self isAt: #@ ] ] whileTrue: [
			(self isAt: #options)
				ifTrue: [ self parseOptionsInto: rule options ]
				ifFalse: [
						| name |
						self next.
						name := self parseIdentifier text.
						rule namedActions at: name put: self parseAction ] ].
	rule block: (self parseRuleBlock: [ self parseLabeledAlternative ]).
	self expectEndOf: rule.
	[ self accept: #catch ] whileTrue: [
			self expect: #arguments.
			rule exceptionHandlers add: self parseAction ].
	(self accept: #finally) ifTrue: [ rule finallyAction: self parseAction ].
	^ rule numberActions
]

{ #category : 'parsing - grammar' }
AntlrGrammarParser >> parsePrequelOf: aGrammar [

	(self isAt: #options) ifTrue: [ ^ self parseOptionsInto: aGrammar options ].
	(self isAt: #tokens) ifTrue: [ ^ aGrammar tokenNames addAll: self parseNamesInBraces ].
	(self isAt: #channels) ifTrue: [
			aGrammar channelsToken: self current.
			^ aGrammar channelNames addAll: self parseNamesInBraces ].
	(self isAt: #import) ifTrue: [ ^ self parseImportsOf: aGrammar ].
	self parseNamedActionOf: aGrammar
]

{ #category : 'parsing - elements' }
AntlrGrammarParser >> parseRangeFrom: aLiteral [

	^ AntlrCharacterRangeNode new
		  token: self next;
		  from: aLiteral;
		  to: self parseLiteral;
		  yourself
]

{ #category : 'parsing - rules' }
AntlrGrammarParser >> parseRuleBlock: aBlock [

	| block |
	block := AntlrBlockNode new.
	block token: (self expect: #':').
	self parseAlternativesOf: block with: aBlock.
	^ block
]

{ #category : 'parsing - elements' }
AntlrGrammarParser >> parseRuleCall [

	| node |
	node := AntlrRuleCallNode new.
	node
		token: self current;
		name: self next text.
	(self isAt: #arguments) ifTrue: [ node arguments: self next text ].
	self parseElementOptionsOf: node.
	^ node
]

{ #category : 'parsing - grammar' }
AntlrGrammarParser >> parseRuleOrModeOf: aGrammar [

	| first rule |
	(self isAt: #mode) ifTrue: [ ^ self parseModeOf: aGrammar ].
	first := self current.
	rule := first type = #ruleName
		        ifTrue: [ self parseParserRule ]
		        ifFalse: [ self parseLexerRuleIn: aGrammar ].
	rule sourceText: (source copyFrom: first start to: (tokens at: position - 1) stop).
	aGrammar rules add: rule
]

{ #category : 'parsing - elements' }
AntlrGrammarParser >> parseSetElement [

	| node |
	(self isAt: #characterSet) ifTrue: [
			node := AntlrCharacterSetNode new.
			node
				token: self current;
				text: self next text.
			^ node ].
	(self isAt: #tokenName) ifTrue: [
			node := AntlrTokenNode new.
			node
				token: self current;
				name: self next text.
			self parseElementOptionsOf: node.
			^ node ].
	(self isAt: #string) ifFalse: [ self unexpected: 'a token, a literal or a set of characters' ].
	node := self parseLiteral.
	(self isAt: #'..') ifTrue: [ ^ self parseRangeFrom: node ].
	self parseElementOptionsOf: node.
	^ node
]

{ #category : 'parsing - elements' }
AntlrGrammarParser >> parseSuffixOf: anElement from: aToken [
	"Read ?, * or + after an element, if there is one, and answer the element or its repetition."

	| suffix node |
	suffix := self current.
	node := suffix type
		        caseOf: {
				        ([ #? ] -> [ AntlrOptionalNode new ]).
				        ([ #* ] -> [ AntlrStarNode new ]).
				        ([ #+ ] -> [ AntlrPlusNode new ]) }
		        otherwise: [ ^ anElement ].
	self next.
	^ node
		  token: suffix;
		  isGreedy: (self accept: #?) not;
		  block: (anElement asBlockFrom: aToken);
		  yourself
]

{ #category : 'errors' }
AntlrGrammarParser >> placeOfRuleAfter: aRule [
	"aRule has no semicolon. Answer the place of the token where the next rule begins, or 0 when what stands here belongs to no other rule."

	| place |
	(#( #':' #returns #locals #@ ) includes: self current type) ifFalse: [ ^ position ].
	place := position - 1.
	(self isAt: #':')
		ifTrue: [ (#( #ruleName #tokenName ) includes: (tokens at: place) type) ifFalse: [ ^ 0 ] ]
		ifFalse: [ [ (tokens at: place) == aRule token or: [ (tokens at: place) type = #ruleName ] ] whileFalse: [ place := place - 1 ] ].
	(tokens at: place) == aRule token ifTrue: [ ^ 0 ].
	^ (tokens at: place - 1) type = #fragment
		  ifTrue: [ place - 1 ]
		  ifFalse: [ place ]
]

{ #category : 'errors' }
AntlrGrammarParser >> recoverDuring: aBlock [
	"After a syntax error, go on behind the next semicolon."

	aBlock
		on: AntlrGrammarSyntaxError
		do: [ :error |
				[ (self isAt: #eof) or: [ self accept: #';' ] ] whileFalse: [ self next ].
				error return ]
]

{ #category : 'errors' }
AntlrGrammarParser >> reportMissingSemicolonOf: aRule [
	"The name of the next rule was read as an element of this one. Go back to it, so that the next rule is read too."

	| next |
	next := self placeOfRuleAfter: aRule.
	next = 0 ifTrue: [ self unexpected: 'an element, | or ;' ].
	log error: 50 at: aRule token message: ('the rule {1} has no semicolon at its end' format: { aRule name }).
	position := next
]

{ #category : 'initialization' }
AntlrGrammarParser >> setSource: aString tokens: aCollection name: aName log: aLog [

	source := aString.
	tokens := aCollection.
	sourceName := aName.
	log := aLog.
	position := 1
]

{ #category : 'errors' }
AntlrGrammarParser >> unexpected: aString [
	"Report that aString should be here, and leave the rule that cannot be read."

	log error: 50 at: self current message: ((self isAt: #eof)
			 ifTrue: [ 'the grammar ends where {1} should follow' format: { aString } ]
			 ifFalse: [
					 '{1} is not expected here: {2} should follow' format: {
							 self currentSource.
							 aString } ]).
	AntlrGrammarSyntaxError signal
]
