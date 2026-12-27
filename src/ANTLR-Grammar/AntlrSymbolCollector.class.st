"
I collect in order the tokens, literals, rule calls, predicates and actions of a grammar.
"
Class {
	#name : 'AntlrSymbolCollector',
	#superclass : 'AntlrNodeVisitor',
	#instVars : [
		'tokens',
		'literals',
		'calls',
		'predicates',
		'actions'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'accessing' }
AntlrSymbolCollector >> actions [

	^ actions
]

{ #category : 'accessing' }
AntlrSymbolCollector >> calls [

	^ calls
]

{ #category : 'initialization' }
AntlrSymbolCollector >> initialize [

	super initialize.
	tokens := OrderedCollection new.
	literals := OrderedCollection new.
	calls := OrderedCollection new.
	predicates := OrderedCollection new.
	actions := OrderedCollection new
]

{ #category : 'accessing' }
AntlrSymbolCollector >> literals [

	^ literals
]

{ #category : 'accessing' }
AntlrSymbolCollector >> predicates [

	^ predicates
]

{ #category : 'accessing' }
AntlrSymbolCollector >> tokens [

	^ tokens
]

{ #category : 'visiting' }
AntlrSymbolCollector >> visitAction: anAction [

	anAction index: actions size.
	actions add: anAction
]

{ #category : 'visiting' }
AntlrSymbolCollector >> visitLiteral: aLiteral [

	literals add: aLiteral
]

{ #category : 'visiting' }
AntlrSymbolCollector >> visitPrecedence: aPrecedence [

	predicates add: aPrecedence
]

{ #category : 'visiting' }
AntlrSymbolCollector >> visitPredicate: aPredicate [
	"The index counts over the whole grammar. The precedence predicates of the left-recursive rules count too."

	aPredicate index: predicates size.
	predicates add: aPredicate
]

{ #category : 'visiting' }
AntlrSymbolCollector >> visitRuleCall: aCall [

	calls add: aCall
]

{ #category : 'visiting' }
AntlrSymbolCollector >> visitToken: aToken [

	tokens add: aToken
]
