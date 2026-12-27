"
I cut the text of a grammar file into tokens. I skip white space and comments, and I find the end of the code between braces by minding the strings and the comments in it.

	(AntlrGrammarScanner on: 'grammar G; a : B ;') scanTokens

An opening bracket begins a set of characters in a lexer rule, and arguments anywhere else.

Internal representation
	text: the grammar
	position: the place of the next character
	line, column: the line and the column of the next character
	start, startLine, startColumn: the place where the current token begins
	sourceName: the name of the file, for the messages
	log: where I report problems
	inLexerRule: true between the colon and the end of a lexer rule
	inOptions: true between the braces of an options block
	tokens: the tokens found so far
"
Class {
	#name : 'AntlrGrammarScanner',
	#superclass : 'Object',
	#instVars : [
		'text',
		'position',
		'line',
		'column',
		'sourceName',
		'log',
		'inLexerRule',
		'tokens',
		'inOptions',
		'start',
		'startLine',
		'startColumn'
	],
	#category : 'ANTLR-Grammar-Reading',
	#package : 'ANTLR-Grammar',
	#tag : 'Reading'
}

{ #category : 'testing' }
AntlrGrammarScanner class >> isNamePart: aCharacter [
	"Answer whether aCharacter may follow in a name."

	| code |
	code := aCharacter codePoint.
	^ (self isNameStart: aCharacter) or: [
			  (code between: 48 and: 57) or: [
				  code = 95 or: [ code = 16rB7 or: [ (code between: 16r300 and: 16r36F) or: [ code between: 16r203F and: 16r2040 ] ] ] ] ]
]

{ #category : 'testing' }
AntlrGrammarScanner class >> isNameStart: aCharacter [
	"Answer whether a name may begin with aCharacter."

	| code |
	code := aCharacter codePoint.
	code < 192 ifTrue: [ ^ (code between: 97 and: 122) or: [ code between: 65 and: 90 ] ].
	^ #( #( 16rC0 16rD6 ) #( 16rD8 16rF6 ) #( 16rF8 16r2FF ) #( 16r370 16r37D ) #( 16r37F 16r1FFF ) #( 16r200C 16r200D )
	     #( 16r2070 16r218F ) #( 16r2C00 16r2FEF ) #( 16r3001 16rD7FF ) #( 16rF900 16rFDCF ) #( 16rFDF0 16rFEFE )
	     #( 16rFF00 16rFFFD ) ) anySatisfy: [ :each | code between: each first and: each last ]
]

{ #category : 'instance creation' }
AntlrGrammarScanner class >> on: aString [

	^ self on: aString named: nil log: AntlrProblemLog new
]

{ #category : 'instance creation' }
AntlrGrammarScanner class >> on: aString named: aName log: aLog [

	^ self new
		  setText: aString name: aName log: aLog;
		  yourself
]

{ #category : 'private' }
AntlrGrammarScanner >> addToken: aSymbol text: aString [

	tokens add: (self tokenOfType: aSymbol text: aString)
]

{ #category : 'private' }
AntlrGrammarScanner >> advance [
	"A carriage return ends a line too when no line feed follows, because Pharo writes the lines of a text that way."

	| char |
	char := text at: position.
	position := position + 1.
	(char = Character lf or: [ char = Character cr and: [ (self isAt: Character lf) not ] ])
		ifTrue: [
				line := line + 1.
				column := 0 ]
		ifFalse: [ column := column + 1 ]
]

{ #category : 'skipping' }
AntlrGrammarScanner >> atComment [

	^ self peek = $/ and: [ position < text size and: [ '/*' includes: (text at: position + 1) ] ]
]

{ #category : 'testing' }
AntlrGrammarScanner >> atEnd [

	^ position > text size
]

{ #category : 'testing' }
AntlrGrammarScanner >> atLineEnd [
	"Answer whether the line, or the text, ends here."

	^ self atEnd or: [ self peek = Character lf or: [ self peek = Character cr ] ]
]

{ #category : 'private' }
AntlrGrammarScanner >> beginToken [

	start := position.
	startLine := line.
	startColumn := column
]

{ #category : 'private' }
AntlrGrammarScanner >> error: aCode message: aString [

	log error: aCode at: (self tokenOfType: #error text: '') message: aString
]

{ #category : 'testing' }
AntlrGrammarScanner >> isAt: aCharacter [

	^ self atEnd not and: [ self peek = aCharacter ]
]

{ #category : 'testing' }
AntlrGrammarScanner >> isBlank: aCharacter [

	^ #( 32 9 10 13 12 16rFEFF ) includes: aCharacter codePoint
]

{ #category : 'scanning' }
AntlrGrammarScanner >> noteColon [
	"The name before the colon says whether a lexer rule begins. After a parenthesis, the colon ends the options of a block, and nothing changes."

	| skipping |
	skipping := false.
	tokens reverseDo: [ :each |
			skipping
				ifTrue: [ each type = #options ifTrue: [ skipping := false ] ]
				ifFalse: [
						each type = #'(' ifTrue: [ ^ self ].
						each type = #tokenName ifTrue: [ ^ inLexerRule := true ].
						each type = #ruleName ifTrue: [ ^ inLexerRule := false ].
						each type = #'}' ifTrue: [ skipping := true ] ] ]
]

{ #category : 'private' }
AntlrGrammarScanner >> peek [

	^ text at: position
]

{ #category : 'private' }
AntlrGrammarScanner >> reportEscapeFrom: first to: last [
	"Report an escape sequence that ANTLR does not know, at the place of its backslash."

	log
		error: 156
		at: ((self tokenOfType: #error text: '')
				 line: line;
				 column: column - (position - first);
				 yourself)
		message: ('{1} is not a valid escape sequence' format: { (text copyFrom: first to: (last min: text size)) })
]

{ #category : 'scanning' }
AntlrGrammarScanner >> scanAction [

	self skipNestedFrom: ${ to: $} comments: true.
	self
		addToken: ((self isAt: $?)
				 ifTrue: [ #predicate ]
				 ifFalse: [ #action ])
		text: self tokenTextInside.
	(self isAt: $?) ifTrue: [ self advance ]
]

{ #category : 'scanning' }
AntlrGrammarScanner >> scanArguments [

	self skipNestedFrom: $[ to: $] comments: false.
	self addToken: #arguments text: self tokenTextInside
]

{ #category : 'scanning' }
AntlrGrammarScanner >> scanCharacterSet [

	self advance.
	[ self atLineEnd or: [ self peek = $] ] ] whileFalse: [
			(self peek = $\ and: [ position < text size ]) ifTrue: [ self advance ].
			self advance ].
	(self isAt: $])
		ifTrue: [ self advance ]
		ifFalse: [ self error: 50 message: 'this set of characters has no closing bracket' ].
	self addToken: #characterSet text: self tokenText
]

{ #category : 'scanning' }
AntlrGrammarScanner >> scanEscape [
	"Read a backslash and what it escapes in a literal."

	| begin |
	begin := position.
	self advance.
	self atEnd ifTrue: [ ^ self ].
	self peek = $u ifTrue: [ ^ self scanUnicodeEscapeFrom: begin ].
	('btnfr''\' includes: self peek) ifFalse: [ self reportEscapeFrom: begin to: position ].
	self advance
]

{ #category : 'scanning' }
AntlrGrammarScanner >> scanInteger [

	[ self atEnd not and: [ self peek between: $0 and: $9 ] ] whileTrue: [ self advance ].
	self addToken: #integer text: self tokenText
]

{ #category : 'scanning' }
AntlrGrammarScanner >> scanName [

	| name |
	[ self atEnd not and: [ self class isNamePart: self peek ] ] whileTrue: [
		self advance ].
	name := self tokenText.
	((#( 'options' 'tokens' 'channels' ) includes: name) and: [
		 self skipToOpeningBrace ]) ifTrue: [
		name = 'options' ifTrue: [ inOptions := true ].
		^ self addToken: name asSymbol text: name ].
	(#( 'import' 'fragment' 'lexer' 'parser' 'grammar' 'returns' 'locals'
	    'throws' 'catch' 'finally' 'mode' ) includes: name) ifTrue: [
		^ self addToken: name asSymbol text: name ].
	self
		addToken: (name first isUppercase
				 ifTrue: [ #tokenName ]
				 ifFalse: [ #ruleName ])
		text: name
]

{ #category : 'scanning' }
AntlrGrammarScanner >> scanPunctuation [

	| char pair |
	char := self peek.
	pair := position < text size
		        ifTrue: [ text copyFrom: position to: position + 1 ]
		        ifFalse: [ '' ].
	(#( '::' '->' '+=' '..' ) includes: pair) ifTrue: [
		self advance; advance.
		^ self addToken: pair asSymbol text: pair ].
	self advance.
	(':,;()<>=?*+|$.@#~}' includes: char) ifFalse: [
		^ self error: 50 message: ('the character {1} has no meaning here' format: { char asString printString }) ].
	char = $: ifTrue: [ self noteColon ].
	(char = $; and: [ inOptions not ]) ifTrue: [ inLexerRule := false ].
	char = $} ifTrue: [ inOptions := false ].
	self addToken: char asSymbol text: char asString
]

{ #category : 'scanning' }
AntlrGrammarScanner >> scanString [

	self advance.
	[ self atLineEnd or: [ self peek = $' ] ] whileFalse: [
			self peek = $\
				ifTrue: [ self scanEscape ]
				ifFalse: [ self advance ] ].
	(self isAt: $')
		ifTrue: [
				self advance.
				self addToken: #string text: self tokenText ]
		ifFalse: [
				self error: 152 message: 'this literal has no closing quote'.
				self addToken: #string text: self tokenText , '''' ]
]

{ #category : 'scanning' }
AntlrGrammarScanner >> scanToken [

	| char |
	self beginToken.
	char := self peek.
	(self class isNameStart: char) ifTrue: [ ^ self scanName ].
	(char between: $0 and: $9) ifTrue: [ ^ self scanInteger ].
	char = $' ifTrue: [ ^ self scanString ].
	char = ${ ifTrue: [ ^ self scanAction ].
	char = $[ ifTrue: [
			^ inLexerRule
				  ifTrue: [ self scanCharacterSet ]
				  ifFalse: [ self scanArguments ] ].
	self scanPunctuation
]

{ #category : 'scanning' }
AntlrGrammarScanner >> scanTokens [
	"Answer all the tokens of the grammar. The last one has the type #eof."

	[ self atEnd ] whileFalse: [
			self skipIgnored.
			self atEnd ifFalse: [ self scanToken ] ].
	self beginToken.
	self addToken: #eof text: '<EOF>'.
	^ tokens
]

{ #category : 'scanning' }
AntlrGrammarScanner >> scanUnicodeEscapeFrom: anInteger [
	"Read uXXXX or u{X...}. The backslash is at anInteger. The greatest code point is 10FFFF."

	| digits |
	self advance.
	(self isAt: ${)
		ifTrue: [
				self advance.
				digits := self skipHexadecimalDigits: 10.
				((digits between: 1 and: 6) and: [ self isAt: $} ])
					ifTrue: [
							self advance.
							(AntlrEscapes readCodePointFrom: (text copyFrom: anInteger + 2 to: position - 1) readStream) ifNil: [
								self reportEscapeFrom: anInteger to: position - 1 ] ]
					ifFalse: [ self reportEscapeFrom: anInteger to: position - 1 ] ]
		ifFalse: [
				digits := self skipHexadecimalDigits: 4.
				digits < 4 ifTrue: [ self reportEscapeFrom: anInteger to: position - 1 ] ]
]

{ #category : 'initialization' }
AntlrGrammarScanner >> setText: aString name: aName log: aLog [

	text := aString.
	sourceName := aName.
	log := aLog.
	position := 1.
	line := 1.
	column := 0.
	inLexerRule := false.
	inOptions := false.
	tokens := OrderedCollection new
]

{ #category : 'skipping' }
AntlrGrammarScanner >> skipComment [

	| commentLine commentColumn |
	(text at: position + 1) = $/ ifTrue: [ ^ [ self atLineEnd ] whileFalse: [ self advance ] ].
	commentLine := line.
	commentColumn := column.
	self
		advance;
		advance.
	[ position < text size and: [ self peek = $* and: [ (text at: position + 1) = $/ ] ] ] whileFalse: [
			self atEnd ifTrue: [
					^ log
						  error: 50
						  at: ((self tokenOfType: #error text: '')
								   line: commentLine;
								   column: commentColumn;
								   yourself)
						  message: 'this comment has no end' ].
			self advance ].
	self
		advance;
		advance
]

{ #category : 'scanning' }
AntlrGrammarScanner >> skipHexadecimalDigits: aMaximum [

	| count |
	count := 0.
	[ count < aMaximum and: [ self atEnd not and: [ '0123456789abcdefABCDEF' includes: self peek ] ] ] whileTrue: [
			self advance.
			count := count + 1 ].
	^ count
]

{ #category : 'skipping' }
AntlrGrammarScanner >> skipIgnored [
	"Skip white space and comments. A byte order mark counts as white space."

	[ self atEnd ] whileFalse: [
			(self isBlank: self peek)
				ifTrue: [ self advance ]
				ifFalse: [
						self atComment ifFalse: [ ^ self ].
						self skipComment ] ]
]

{ #category : 'scanning' }
AntlrGrammarScanner >> skipNestedFrom: open to: close comments: aBoolean [
	"Read the code between two characters that may be nested. Those in a string, or in a comment when aBoolean, do not count."

	| depth char |
	depth := 0.
	[
		self atEnd ifTrue: [ ^ self error: 50 message: ('the code that begins here has no closing {1}' format: { close }) ].
		char := self peek.
		char = open ifTrue: [ depth := depth + 1 ].
		char = close ifTrue: [ depth := depth - 1 ].
		(char = $' or: [ char = $" ])
			ifTrue: [ self skipQuoted: char ]
			ifFalse: [
					(aBoolean and: [ self atComment ])
						ifTrue: [ self skipComment ]
						ifFalse: [
								(char = $\ and: [ position < text size ]) ifTrue: [ self advance ].
								self advance ] ].
		depth = 0 ] whileFalse
]

{ #category : 'scanning' }
AntlrGrammarScanner >> skipQuoted: aCharacter [

	self advance.
	[ self atEnd or: [ self peek = aCharacter ] ] whileFalse: [
			(self peek = $\ and: [ position < text size ]) ifTrue: [ self advance ].
			self advance ].
	self atEnd ifFalse: [ self advance ]
]

{ #category : 'scanning' }
AntlrGrammarScanner >> skipToOpeningBrace [
	"The word options, tokens or channels begins a block only when a brace follows. Read the brace and answer true, or read nothing and answer false."

	| next |
	next := position.
	[ next <= text size and: [ self isBlank: (text at: next) ] ] whileTrue: [ next := next + 1 ].
	(next <= text size and: [ (text at: next) = ${ ]) ifFalse: [ ^ false ].
	[ position <= next ] whileTrue: [ self advance ].
	^ true
]

{ #category : 'private' }
AntlrGrammarScanner >> tokenOfType: aSymbol text: aString [

	^ AntlrGrammarToken new
		  type: aSymbol;
		  text: aString;
		  start: start;
		  stop: position - 1;
		  line: startLine;
		  column: startColumn;
		  sourceName: sourceName;
		  yourself
]

{ #category : 'private' }
AntlrGrammarScanner >> tokenText [

	^ text copyFrom: start to: position - 1
]

{ #category : 'private' }
AntlrGrammarScanner >> tokenTextInside [
	"Answer the text of the token without the character at each end. There is only one end when the grammar stops behind it."

	^ text copyFrom: start + 1 to: (position - 2 max: start)
]
