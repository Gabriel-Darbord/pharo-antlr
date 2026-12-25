"
I cut a text into tokens. The blocks that stand for the actions and the predicates of a lexer grammar get me as argument.

	lexer := grammar lexerOn: 'a = 1'.
	lexer nextToken

What an action can do: skip, more, type:, channel:, text:, mode:, pushMode:, popMode. What a predicate can ask: text, line, column, position, peek:.

A subclass can stand for the superclass that a grammar names.

Internal representation
	automaton: matches the tokens
	classes: the classes of the characters, as the automaton has them
	source: the text
	size: its number of characters
	position: the place of the next character
	tokenStart: the place where the token begins
	matchStart: the place where the rule begins. It is not the same after the command more.
	mode: the number of the mode, from 0
	modes: the modes to come back to
	type: the type that an action gave the token, or nil
	channel: the channel of the token
	text: the text that an action gave the token, or nil
	line: the line of the token
	lineStart, nextLineStart: where this line and the next one begin
	errors: what I could not read
	tokenCount: the number of tokens I made
	isAtEnd: whether the next token is the one of the end
"
Class {
	#name : 'AntlrLexer',
	#superclass : 'Object',
	#instVars : [
		'automaton',
		'classes',
		'source',
		'size',
		'position',
		'tokenStart',
		'matchStart',
		'mode',
		'modes',
		'type',
		'channel',
		'text',
		'line',
		'lineStart',
		'nextLineStart',
		'errors',
		'tokenCount',
		'isAtEnd'
	],
	#category : 'ANTLR-Runtime-Lexing',
	#package : 'ANTLR-Runtime',
	#tag : 'Lexing'
}

{ #category : 'accessing' }
AntlrLexer class >> skippedType [

	^ -3
]

{ #category : 'accessing' }
AntlrLexer class >> unfinishedType [

	^ -2
]

{ #category : 'private' }
AntlrLexer >> accept: aState upTo: end failedAt: anIndex [
	"aState is the last one where a token could end, or nil. Answer the type of the token."

	aState ifNil: [
			position := anIndex.
			(anIndex > size and: [ anIndex = matchStart ]) ifTrue: [ ^ -1 ].
			self reportError.
			position := size + 1 min: anIndex + 1.
			^ self class skippedType ].
	position := end.
	aState actions ifNotNil: [ :list | list runOn: self ].
	^ aState tokenType
]

{ #category : 'testing' }
AntlrLexer >> accepts: aTransition isSpeculative: aBoolean [
	"Ask a predicate. When a character was seen but not consumed, the predicate must find me behind it."

	| start |
	start := position.
	(aBoolean and: [ position <= size ]) ifTrue: [ position := position + 1 ].
	^ [ (automaton predicates at: aTransition predicateIndex) cull: self ] ensure: [ position := start ]
]

{ #category : 'private' }
AntlrLexer >> after: aState over: aClass at: anIndex [

	position := anIndex.
	^ automaton after: aState over: aClass for: self
]

{ #category : 'initialization' }
AntlrLexer >> automaton: anAutomaton source: aString [

	automaton := anAutomaton.
	classes := anAutomaton classes.
	source := aString.
	size := aString size.
	self findNextLine
]

{ #category : 'private' }
AntlrLexer >> beginToken [

	tokenStart := position.
	self findLine.
	channel := 0.
	text := nil
]

{ #category : 'accessing' }
AntlrLexer >> channel [

	^ channel
]

{ #category : 'actions' }
AntlrLexer >> channel: anInteger [

	channel := anInteger
]

{ #category : 'accessing' }
AntlrLexer >> column [
	"Answer the number of characters between the beginning of the line and my position."

	^ position - 1 - (source lastIndexOf: Character lf startingAt: position - 1 ifAbsent: [ 0 ])
]

{ #category : 'accessing' }
AntlrLexer >> errors [

	^ errors
]

{ #category : 'accessing' }
AntlrLexer >> errors: aCollection [
	"The parser gives me its own collection, so the errors stand in the order they were found."

	errors := aCollection
]

{ #category : 'private' }
AntlrLexer >> findLine [
	"Go to the line where the token begins."

	[ tokenStart >= nextLineStart ] whileTrue: [
			line := line + 1.
			lineStart := nextLineStart.
			self findNextLine ]
]

{ #category : 'private' }
AntlrLexer >> findNextLine [

	| index |
	index := source indexOf: Character lf startingAt: lineStart.
	nextLineStart := index = 0
		                 ifTrue: [ size + 2 ]
		                 ifFalse: [ index + 1 ]
]

{ #category : 'initialization' }
AntlrLexer >> initialize [

	super initialize.
	errors := OrderedCollection new.
	position := tokenStart := matchStart := lineStart := line := 1.
	mode := tokenCount := channel := 0.
	modes := OrderedCollection new.
	isAtEnd := false
]

{ #category : 'accessing' }
AntlrLexer >> line [
	"Answer the line of my position, from 1."

	^ line + ((source copyFrom: lineStart to: position - 1) occurrencesOf: Character lf)
]

{ #category : 'private' }
AntlrLexer >> match [
	"Go from state to state as long as there is a way, and answer the type of the longest token."

	| state next index codePoint class accepted end failure |
	matchStart := index := position.
	failure := automaton failure.
	state := automaton startOf: mode for: self.
	state tokenType ifNotNil: [
			accepted := state.
			end := index ].
	[ index <= size ] whileTrue: [
			codePoint := source basicAt: index.
			class := (classes pageAt: (codePoint bitShift: -8) + 1) at: (codePoint bitAnd: 255) + 1.
			next := (state targets at: class) ifNil: [ self after: state over: class at: index ].
			next == failure ifTrue: [ ^ self accept: accepted upTo: end failedAt: index ].
			index := index + 1.
			next tokenType ifNotNil: [
					accepted := next.
					end := index ].
			state := next ].
	next := (state targets at: 1) ifNil: [ self after: state over: 1 at: index ].
	next tokenType ifNotNil: [
			accepted := next.
			end := index ].
	^ self accept: accepted upTo: end failedAt: index
]

{ #category : 'accessing' }
AntlrLexer >> matchStart [

	^ matchStart
]

{ #category : 'accessing' }
AntlrLexer >> mode [

	^ mode
]

{ #category : 'actions' }
AntlrLexer >> mode: anInteger [

	mode := anInteger
]

{ #category : 'actions' }
AntlrLexer >> more [
	"Let the next rule go on with this token."

	type := self class unfinishedType
]

{ #category : 'private' }
AntlrLexer >> newToken [
	"A subclass can give the token another type or another text here."

	tokenCount := tokenCount + 1.
	^ AntlrToken new
		  source: source;
		  type: type;
		  channel: channel;
		  start: tokenStart;
		  stop: position - 1;
		  line: line;
		  column: tokenStart - lineStart;
		  index: tokenCount;
		  text: text;
		  yourself
]

{ #category : 'running' }
AntlrLexer >> nextToken [

	[ isAtEnd ] whileFalse: [
			self beginToken.
			self readToken.
			type = self class skippedType ifFalse: [ ^ self newToken ] ].
	tokenStart := position.
	self findLine.
	type := -1.
	channel := 0.
	text := nil.
	^ self newToken
]

{ #category : 'accessing' }
AntlrLexer >> peek: anInteger [
	"Answer a character after my position, or nil after the end: peek: 1 is the next one. peek: -1 is the last one read."

	^ source
		  at: (anInteger < 0
				   ifTrue: [ position + anInteger ]
				   ifFalse: [ position + anInteger - 1 ])
		  ifAbsent: [ nil ]
]

{ #category : 'actions' }
AntlrLexer >> popMode [

	modes ifEmpty: [
			^ AntlrRunError signal: ('line {1}:{2} popMode has no pushMode before it' format: {
						   self tokenLine.
						   self tokenColumn }) ].
	mode := modes removeLast
]

{ #category : 'accessing' }
AntlrLexer >> position [

	^ position
]

{ #category : 'accessing' }
AntlrLexer >> position: anInteger [

	position := anInteger
]

{ #category : 'actions' }
AntlrLexer >> pushMode: anInteger [

	modes addLast: mode.
	mode := anInteger
]

{ #category : 'private' }
AntlrLexer >> readToken [
	"Match one rule, and others as long as they ask for more."

	[
		| matched |
		type := nil.
		matched := self match.
		isAtEnd := position > size.
		type ifNil: [ type := matched ].
		type = self class unfinishedType ] whileTrue
]

{ #category : 'private' }
AntlrLexer >> reportError [

	| unread |
	unread := source copyFrom: tokenStart to: (position min: size).
	errors add: (AntlrSyntaxError new
			 line: self tokenLine;
			 column: self tokenColumn;
			 messageText:
				 (String streamContents: [ :stream | stream << 'token recognition error at: ''' << (AntlrToken visibleFormOf: unread) << '''' ]);
			 recognizer: self;
			 yourself)
]

{ #category : 'running' }
AntlrLexer >> runAction: anIndex [

	automaton actions at: anIndex ifPresent: [ :block | block cull: self ]
]

{ #category : 'actions' }
AntlrLexer >> skip [

	type := self class skippedType
]

{ #category : 'accessing' }
AntlrLexer >> source [

	^ source
]

{ #category : 'accessing' }
AntlrLexer >> text [
	"Answer the text of the token up to my position."

	^ text ifNil: [ source copyFrom: tokenStart to: position - 1 ]
]

{ #category : 'actions' }
AntlrLexer >> text: aString [

	text := aString
]

{ #category : 'accessing' }
AntlrLexer >> tokenColumn [

	^ tokenStart - lineStart
]

{ #category : 'accessing' }
AntlrLexer >> tokenLine [

	^ line
]

{ #category : 'accessing' }
AntlrLexer >> tokenStart [

	^ tokenStart
]

{ #category : 'running' }
AntlrLexer >> tokens [
	"Answer all the tokens that are left, with the one of the end."

	^ Array streamContents: [ :stream |
			  | token |
			  [
				  token := self nextToken.
				  stream nextPut: token.
				  token isEnd ] whileFalse ]
]

{ #category : 'accessing' }
AntlrLexer >> type [

	^ type
]

{ #category : 'actions' }
AntlrLexer >> type: anInteger [

	type := anInteger
]
