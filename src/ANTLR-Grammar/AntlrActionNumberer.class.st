"
I number the actions and the predicates of a rule in the order of the source. A block given for a predicate names it by the rule and this number.
"
Class {
	#name : 'AntlrActionNumberer',
	#superclass : 'AntlrNodeVisitor',
	#instVars : [
		'actions',
		'predicates'
	],
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'initialization' }
AntlrActionNumberer >> initialize [

	super initialize.
	actions := 0.
	predicates := 0
]

{ #category : 'visiting' }
AntlrActionNumberer >> visitAction: anAction [

	actions := actions + 1.
	anAction sourceIndex: actions
]

{ #category : 'visiting' }
AntlrActionNumberer >> visitPredicate: aPredicate [

	predicates := predicates + 1.
	aPredicate sourceIndex: predicates
]
