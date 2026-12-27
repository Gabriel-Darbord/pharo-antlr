"
I am a rule of a grammar.

Internal representation
	name: my name
	index: my place among the rules, from 0
	isFragment: true for a fragment rule of a lexer
	modeName: the mode of a lexer rule
	arguments, returns, locals: the text between the brackets, or nil
	options: my options
	namedActions: the actions @init and @after, by name
	exceptionHandlers: the actions of the catch clauses
	finallyAction: the action of the finally clause, or nil
	block: my alternatives, an AntlrBlockNode
	isLeftRecursive: true when I was rewritten because I called myself on my left
	isImplicit: true for the rule made from a literal of a combined grammar
	sourceName: the file I come from
	sourceText: how I am written in the grammar
"
Class {
	#name : 'AntlrRuleNode',
	#superclass : 'AntlrNode',
	#instVars : [
		'name',
		'index',
		'isFragment',
		'modeName',
		'arguments',
		'returns',
		'locals',
		'options',
		'namedActions',
		'exceptionHandlers',
		'finallyAction',
		'block',
		'isLeftRecursive',
		'isImplicit',
		'sourceName',
		'sourceText'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrRuleNode >> acceptVisitor: aVisitor [

	^ aVisitor visitRule: self
]

{ #category : 'accessing' }
AntlrRuleNode >> alternatives [

	^ block alternatives
]

{ #category : 'accessing' }
AntlrRuleNode >> arguments [

	^ arguments
]

{ #category : 'accessing' }
AntlrRuleNode >> arguments: anObject [

	arguments := anObject
]

{ #category : 'accessing' }
AntlrRuleNode >> block [

	^ block
]

{ #category : 'accessing' }
AntlrRuleNode >> block: anObject [

	block := anObject
]

{ #category : 'accessing' }
AntlrRuleNode >> exceptionHandlers [

	^ exceptionHandlers
]

{ #category : 'accessing' }
AntlrRuleNode >> finallyAction [

	^ finallyAction
]

{ #category : 'accessing' }
AntlrRuleNode >> finallyAction: anObject [

	finallyAction := anObject
]

{ #category : 'accessing' }
AntlrRuleNode >> hasTypeOrMoreCommand [
	"Answer whether the rule gives no token of its own."

	^ block alternatives anySatisfy: [ :each | each commands anySatisfy: [ :command | command changesType ] ]
]

{ #category : 'accessing' }
AntlrRuleNode >> index [

	^ index
]

{ #category : 'accessing' }
AntlrRuleNode >> index: anObject [

	index := anObject
]

{ #category : 'initialization' }
AntlrRuleNode >> initialize [

	super initialize.
	isFragment := false.
	isLeftRecursive := false.
	isImplicit := false.
	modeName := 'DEFAULT_MODE'.
	options := OrderedDictionary new.
	namedActions := OrderedDictionary new.
	exceptionHandlers := OrderedCollection new
]

{ #category : 'accessing' }
AntlrRuleNode >> isFragment [

	^ isFragment
]

{ #category : 'accessing' }
AntlrRuleNode >> isFragment: anObject [

	isFragment := anObject
]

{ #category : 'accessing' }
AntlrRuleNode >> isImplicit [

	^ isImplicit
]

{ #category : 'accessing' }
AntlrRuleNode >> isImplicit: anObject [

	isImplicit := anObject
]

{ #category : 'accessing' }
AntlrRuleNode >> isLeftRecursive [

	^ isLeftRecursive
]

{ #category : 'accessing' }
AntlrRuleNode >> isLeftRecursive: anObject [

	isLeftRecursive := anObject
]

{ #category : 'testing' }
AntlrRuleNode >> isLexerRule [

	^ name first isUppercase
]

{ #category : 'accessing' }
AntlrRuleNode >> line [

	^ token line
]

{ #category : 'accessing' }
AntlrRuleNode >> literalAlias [
	"Answer the literal that is another way to write the token of this rule, or nil. ANTLR takes a rule with one literal, one action at most, and two commands at most of which one has an argument."

	| alternative |
	(isFragment or: [ options isNotEmpty or: [ block alternatives size ~= 1 or: [ block options isNotEmpty ] ] ]) ifTrue: [ ^ nil ].
	alternative := block alternatives first.
	(alternative commands size > 2 or: [ (alternative commands count: [ :each | each argument isNotNil ]) > 1 ]) ifTrue: [ ^ nil ].
	(alternative elements size between: 1 and: (alternative commands isEmpty
			  ifTrue: [ 2 ]
			  ifFalse: [ 1 ])) ifFalse: [ ^ nil ].
	(alternative elements allButFirst allSatisfy: [ :each | each isEmptyMatch and: [ each options isEmpty ] ]) ifFalse: [ ^ nil ].
	^ alternative elements first aliasLiteral
]

{ #category : 'accessing' }
AntlrRuleNode >> locals [

	^ locals
]

{ #category : 'accessing' }
AntlrRuleNode >> locals: anObject [

	locals := anObject
]

{ #category : 'accessing' }
AntlrRuleNode >> modeName [

	^ modeName
]

{ #category : 'accessing' }
AntlrRuleNode >> modeName: anObject [

	modeName := anObject
]

{ #category : 'accessing' }
AntlrRuleNode >> name [

	^ name
]

{ #category : 'accessing' }
AntlrRuleNode >> name: anObject [

	name := anObject
]

{ #category : 'accessing' }
AntlrRuleNode >> namedActions [

	^ namedActions
]

{ #category : 'accessing' }
AntlrRuleNode >> namedActions: anObject [

	namedActions := anObject
]

{ #category : 'numbering' }
AntlrRuleNode >> numberActions [
	"Number the actions of the rule, its predicates, and its calls with arguments, from 1 in the order of the source."

	AntlrActionNumberer new visit: self
]

{ #category : 'accessing' }
AntlrRuleNode >> options [

	^ options
]

{ #category : 'accessing' }
AntlrRuleNode >> options: anObject [

	options := anObject
]

{ #category : 'printing' }
AntlrRuleNode >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< '(';
		print: name;
		<< ')'
]

{ #category : 'accessing' }
AntlrRuleNode >> returns [

	^ returns
]

{ #category : 'accessing' }
AntlrRuleNode >> returns: anObject [

	returns := anObject
]

{ #category : 'accessing' }
AntlrRuleNode >> sourceName [

	^ sourceName
]

{ #category : 'accessing' }
AntlrRuleNode >> sourceName: anObject [

	sourceName := anObject
]

{ #category : 'accessing' }
AntlrRuleNode >> sourceText [
	"Answer me as I am written in the grammar."

	^ sourceText
]

{ #category : 'accessing' }
AntlrRuleNode >> sourceText: aString [

	sourceText := aString
]
