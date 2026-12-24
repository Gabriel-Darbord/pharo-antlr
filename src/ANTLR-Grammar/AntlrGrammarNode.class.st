"
I am the tree of a whole grammar file.

Internal representation
	kind: #lexer, #parser or #combined
	name: the name of the grammar
	sourceName: the name of the file
	options: the options of the grammar, an OrderedDictionary from a name to a value
	tokenNames: the tokens of the tokens block, AntlrGrammarToken
	channelNames: the tokens of the channels block
	imports: the tokens that name the imported grammars
	namedActions: the actions such as @members, an OrderedDictionary from scope::name to an AntlrActionNode
	rules: the rules, AntlrRuleNode, those of all the modes included
	modeNames: the names of the modes of a lexer, in order
"
Class {
	#name : 'AntlrGrammarNode',
	#superclass : 'AntlrNode',
	#instVars : [
		'kind',
		'name',
		'sourceName',
		'options',
		'tokenNames',
		'channelNames',
		'imports',
		'namedActions',
		'rules',
		'modeNames',
		'channelsToken',
		'modeTokens'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrGrammarNode >> acceptVisitor: aVisitor [

	^ aVisitor visitGrammar: self
]

{ #category : 'adding' }
AntlrGrammarNode >> addImportedRule: aRule [
	"Put the rule behind those of its mode. A rule I have already hides it."

	| position |
	(self includesRuleNamed: aRule name) ifTrue: [ ^ self ].
	position := rules findLast: [ :each | each modeName = aRule modeName ].
	position = 0 ifTrue: [ aRule modeName = 'DEFAULT_MODE' ifFalse: [ position := rules size ] ].
	rules add: aRule beforeIndex: position + 1
]

{ #category : 'adding' }
AntlrGrammarNode >> addMode: aToken [
	"The rules that follow belong to this mode. A grammar may come back to a mode it has left."

	modeTokens at: aToken text put: aToken.
	modeNames remove: aToken text ifAbsent: [  ].
	modeNames add: aToken text
]

{ #category : 'accessing' }
AntlrGrammarNode >> channelNames [

	^ channelNames
]

{ #category : 'accessing' }
AntlrGrammarNode >> channelNames: anObject [

	channelNames := anObject
]

{ #category : 'accessing' }
AntlrGrammarNode >> channelsToken [
	"Answer the token that begins the block of channels, or nil."

	^ channelsToken
]

{ #category : 'accessing' }
AntlrGrammarNode >> channelsToken: aToken [

	channelsToken := aToken
]

{ #category : 'accessing' }
AntlrGrammarNode >> imports [

	^ imports
]

{ #category : 'accessing' }
AntlrGrammarNode >> imports: anObject [

	imports := anObject
]

{ #category : 'testing' }
AntlrGrammarNode >> includesRuleNamed: aString [

	^ rules anySatisfy: [ :each | each name = aString ]
]

{ #category : 'initialization' }
AntlrGrammarNode >> initialize [

	super initialize.
	options := OrderedDictionary new.
	tokenNames := OrderedCollection new.
	channelNames := OrderedCollection new.
	imports := OrderedCollection new.
	namedActions := OrderedDictionary new.
	rules := OrderedCollection new.
	modeNames := OrderedCollection with: 'DEFAULT_MODE'.
	modeTokens := Dictionary new
]

{ #category : 'testing' }
AntlrGrammarNode >> isCombined [

	^ kind = #combined
]

{ #category : 'testing' }
AntlrGrammarNode >> isLexer [

	^ kind = #lexer
]

{ #category : 'testing' }
AntlrGrammarNode >> isParser [

	^ kind = #parser
]

{ #category : 'accessing' }
AntlrGrammarNode >> kind [

	^ kind
]

{ #category : 'accessing' }
AntlrGrammarNode >> kind: anObject [

	kind := anObject
]

{ #category : 'accessing' }
AntlrGrammarNode >> modeNames [

	^ modeNames
]

{ #category : 'accessing' }
AntlrGrammarNode >> modeNames: anObject [

	modeNames := anObject
]

{ #category : 'accessing' }
AntlrGrammarNode >> modeTokens [
	"Answer the token that names each mode, by the name."

	^ modeTokens
]

{ #category : 'accessing' }
AntlrGrammarNode >> modeTokens: anObject [

	modeTokens := anObject
]

{ #category : 'accessing' }
AntlrGrammarNode >> name [

	^ name
]

{ #category : 'accessing' }
AntlrGrammarNode >> name: anObject [

	name := anObject
]

{ #category : 'accessing' }
AntlrGrammarNode >> namedActions [

	^ namedActions
]

{ #category : 'accessing' }
AntlrGrammarNode >> namedActions: anObject [

	namedActions := anObject
]

{ #category : 'accessing' }
AntlrGrammarNode >> optionNamed: aString [
	"Answer the text of an option without the quotes it may have, or nil."

	^ (options at: aString ifAbsent: [ ^ nil ]) text trimBoth: [ :each | each = $' ]
]

{ #category : 'accessing' }
AntlrGrammarNode >> options [

	^ options
]

{ #category : 'accessing' }
AntlrGrammarNode >> options: anObject [

	options := anObject
]

{ #category : 'printing' }
AntlrGrammarNode >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< '(';
		print: name;
		<< ')'
]

{ #category : 'accessing' }
AntlrGrammarNode >> ruleNamed: aString ifAbsent: aBlock [

	^ rules detect: [ :each | each name = aString ] ifNone: aBlock
]

{ #category : 'accessing' }
AntlrGrammarNode >> rules [

	^ rules
]

{ #category : 'accessing' }
AntlrGrammarNode >> rules: anObject [

	rules := anObject
]

{ #category : 'accessing' }
AntlrGrammarNode >> sourceName [

	^ sourceName
]

{ #category : 'accessing' }
AntlrGrammarNode >> sourceName: anObject [

	sourceName := anObject
]

{ #category : 'accessing' }
AntlrGrammarNode >> tokenNames [

	^ tokenNames
]

{ #category : 'accessing' }
AntlrGrammarNode >> tokenNames: anObject [

	tokenNames := anObject
]
