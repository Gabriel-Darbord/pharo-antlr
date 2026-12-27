"
I give a token type to each token name and to each literal of a grammar, from 1 upwards, in the order in which ANTLR does.

	AntlrTokenTable new
		defineName: 'PLUS' literal: '''+''';
		typeOf: '''+'''
"
Class {
	#name : 'AntlrTokenTable',
	#superclass : 'Object',
	#instVars : [
		'names',
		'literals',
		'typeNames',
		'maxType'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'instance creation' }
AntlrTokenTable class >> fromTokensFile: aString [
	"Read lines as ID=1 or '+'=2."

	| table |
	table := self new.
	aString lines do: [ :line |
			| index |
			index := line lastIndexOf: $=.
			index > 1 ifTrue: [ table defineToken: (line first: index - 1) trimRight type: (line allButFirst: index) trimBoth asInteger ] ].
	^ table
]

{ #category : 'converting' }
AntlrTokenTable >> asVocabulary [
	"Answer the names for the lexer and the parser. The names T__0 and so on, which stand for literals without a rule, stay out."

	| vocabulary |
	vocabulary := AntlrVocabulary new.
	typeNames keysAndValuesDo: [ :type :name |
		(name first = $' or: [ name beginsWith: 'T__' ]) ifFalse: [ vocabulary symbolicNames at: type put: name ] ].
	literals keysAndValuesDo: [ :literal :type |
		vocabulary literalNames at: type ifAbsentPut: [ AntlrEscapes displayFormOf: literal ] ].
	^ vocabulary
]

{ #category : 'adding' }
AntlrTokenTable >> defineLiteral: aLiteral type: anInteger [

	literals at: aLiteral ifAbsentPut: [
			self name: aLiteral type: anInteger.
			anInteger ]
]

{ #category : 'adding' }
AntlrTokenTable >> defineName: aString [
	"Give the name the next free type, unless it has one."

	^ (self typeOf: aString) ifNil: [ self defineName: aString type: maxType + 1 ]
]

{ #category : 'adding' }
AntlrTokenTable >> defineName: aString literal: aLiteral [
	"The literal is another way to write the token."

	literals at: aLiteral put: (self defineName: aString)
]

{ #category : 'adding' }
AntlrTokenTable >> defineName: aString type: anInteger [

	(self typeOf: aString) ifNotNil: [ :type | ^ type ].
	names at: aString put: anInteger.
	self name: aString type: anInteger.
	^ anInteger
]

{ #category : 'defining' }
AntlrTokenTable >> defineToken: aString type: anInteger [
	"Define a name, or a literal with its quotes."

	aString first = $'
		ifTrue: [ self defineLiteral: aString type: anInteger ]
		ifFalse: [ self defineName: aString type: anInteger ]
]

{ #category : 'adding' }
AntlrTokenTable >> import: aTokenTable [
	"Take over the types of another grammar."

	aTokenTable namesDo: [ :name :type | self defineName: name type: type ].
	aTokenTable literalsDo: [ :literal :type | self defineLiteral: literal type: type ].
	maxType := maxType max: aTokenTable maxType
]

{ #category : 'testing' }
AntlrTokenTable >> includesLiteral: aLiteral [

	^ literals includesKey: aLiteral
]

{ #category : 'initialization' }
AntlrTokenTable >> initialize [

	super initialize.
	names := OrderedDictionary new.
	literals := OrderedDictionary new.
	typeNames := Dictionary new.
	maxType := 0
]

{ #category : 'enumerating' }
AntlrTokenTable >> literalsDo: aBlock [

	literals keysAndValuesDo: aBlock
]

{ #category : 'accessing' }
AntlrTokenTable >> maxType [

	^ maxType
]

{ #category : 'private' }
AntlrTokenTable >> name: aString type: anInteger [
	"The first name of a type stays, but a name replaces a literal."

	maxType := maxType max: anInteger.
	((typeNames at: anInteger ifAbsent: [ '''' ]) beginsWith: '''') ifTrue: [ typeNames at: anInteger put: aString ]
]

{ #category : 'enumerating' }
AntlrTokenTable >> namesDo: aBlock [

	names keysAndValuesDo: aBlock
]

{ #category : 'removing' }
AntlrTokenTable >> removeLiteral: aLiteral [
	"Forget a literal that more than one rule matches."

	literals removeKey: aLiteral ifAbsent: [ ]
]

{ #category : 'accessing' }
AntlrTokenTable >> typeOf: aString [
	"Answer the type of a token name or of a literal with its quotes, or nil."

	aString = 'EOF' ifTrue: [ ^ -1 ].
	^ aString first = $'
		  ifTrue: [ literals at: aString ifAbsent: [ nil ] ]
		  ifFalse: [ names at: aString ifAbsent: [ nil ] ]
]
