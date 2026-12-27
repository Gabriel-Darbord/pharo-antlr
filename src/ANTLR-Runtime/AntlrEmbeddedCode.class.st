"
I hold what stands for the code that a grammar has inside. A grammar has its code in the language of a target, such as Java, and Pharo cannot run it. So each piece gets a block. A piece is found by the name of its rule and by its number there: the first predicate of a rule has the number 1, and so has its first action.

	AntlrGrammar
		fromString: 'grammar Even; s : ( {count % 2 == 0}? A | B {count++;} )* EOF; A : ''a''; B : ''b'';'
		code: [ :code |
			| count |
			count := 0.
			code predicate: 1 of: 's' do: [ count even ].
			code action: 1 of: 's' do: [ count := count + 1 ] ]

The blocks of a lexer rule get the lexer. The blocks of a parser rule get the parser and the node of the rule in the tree. They can take fewer arguments.

A grammar with the option superClass, or with members, needs a class: AntlrLexer or AntlrParser when the blocks do all the work, or a subclass that does what these members do. For the option contextSuperClass, nodeClass: takes a subclass of AntlrRuleTree. This one is not required, because the tree has the same nodes without it.

When the code of a grammar can be translated by a program, translator: takes a block that does it.
"
Class {
	#name : 'AntlrEmbeddedCode',
	#superclass : 'Object',
	#instVars : [
		'blocks',
		'used',
		'isIgnoringActions',
		'lexerClass',
		'parserClass',
		'nodeClass',
		'translator'
	],
	#category : 'ANTLR-Runtime-Embedded Code',
	#package : 'ANTLR-Runtime',
	#tag : 'Embedded Code'
}

{ #category : 'blocks' }
AntlrEmbeddedCode >> action: anIndex of: aRuleName do: aBlock [

	self
		put: aBlock
		as: #action
		number: anIndex
		of: aRuleName
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> arguments: anIndex of: aRuleName do: aBlock [
	"anIndex counts the calls with arguments in the rule aRuleName. aBlock answers a collection with the values of the arguments, in the order of the rule that is called."

	self
		put: aBlock
		as: #arguments
		number: anIndex
		of: aRuleName
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> beginning: aRuleName do: aBlock [
	"aBlock stands for the @init of the rule."

	self
		put: aBlock
		as: #init
		number: nil
		of: aRuleName
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> blockAs: aKind number: anIndex of: aRuleName [
	"Answer the block, or nil."

	| key |
	key := {
		       aKind.
		       aRuleName.
		       anIndex }.
	used add: key.
	^ blocks at: key ifAbsent: [ nil ]
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> blockFrom: aString as: aKind of: aRuleName [
	"Answer a block for the text of a piece of code, or nil when nobody can translate it."

	^ translator ifNotNil: [ translator cull: aString cull: aKind cull: aRuleName ]
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> end: aRuleName do: aBlock [
	"aBlock stands for the @after of the rule. It runs when the rule had no error."

	self
		put: aBlock
		as: #after
		number: nil
		of: aRuleName
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> error: aRuleName do: aBlock [
	"aBlock stands for all the catch clauses of the rule. It gets the parser, the node and the error."

	self
		put: aBlock
		as: #catch
		number: nil
		of: aRuleName
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> finally: aRuleName do: aBlock [

	self
		put: aBlock
		as: #finally
		number: nil
		of: aRuleName
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> ignoreActions [
	"The actions without a block do nothing. A predicate still needs its block, because the tree depends on it."

	isIgnoringActions := true
]

{ #category : 'initialization' }
AntlrEmbeddedCode >> initialize [

	super initialize.
	blocks := Dictionary new.
	used := Set new.
	isIgnoringActions := false
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> isIgnoringActions [

	^ isIgnoringActions
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> lexerClass [

	^ lexerClass
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> lexerClass: aClass [
	"aClass is AntlrLexer or a subclass of it that does what the members in the grammar do."

	lexerClass := aClass
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> message: anIndex of: aRuleName do: aBlock [
	"aBlock answers the message for a predicate that is false. It stands for the code in its option fail."

	self
		put: aBlock
		as: #fail
		number: anIndex
		of: aRuleName
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> nodeClass [

	^ nodeClass
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> nodeClass: aClass [
	"aClass is a subclass of AntlrRuleTree. All nodes of rules are made from it."

	nodeClass := aClass
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> parserClass [

	^ parserClass
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> parserClass: aClass [
	"aClass is AntlrParser or a subclass of it that does what the members in the grammar do."

	parserClass := aClass
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> predicate: anIndex of: aRuleName do: aBlock [
	"aBlock answers whether the predicate is true."

	self
		put: aBlock
		as: #predicate
		number: anIndex
		of: aRuleName
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> put: aBlock as: aKind number: anIndex of: aRuleName [

	blocks
		at: {
				aKind.
				aRuleName asString.
				anIndex }
		put: aBlock
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> translator: aBlock [
	"aBlock answers the block for a piece of code that has none, or nil. It gets the text, then what it is, such as #action or #predicate, then the name of the rule."

	translator := aBlock
]

{ #category : 'blocks' }
AntlrEmbeddedCode >> unused [
	"Answer descriptions of the blocks that belong to no code of the grammar."

	^ blocks keys reject: [ :each | used includes: each ] thenCollect: [ :each |
			  String streamContents: [ :stream |
					  stream << 'the '.
					  stream << each first.
					  each third ifNotNil: [ :index |
							  stream
								  space;
								  print: index ].
					  stream << ' of the rule ' << each second ] ]
]
