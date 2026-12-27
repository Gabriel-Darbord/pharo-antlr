"
I compute something from a tree. A subclass of me has a method for each rule or alternative that matters. It decides which children it visits.

For the grammar

	grammar Sums;
	s : e EOF ;
	e : e '+' e  # Sum
	  | INT      # Number
	  ;
	INT : [0-9]+ ;
	WS : [ \n]+ -> skip ;

a visitor that computes the value has these two methods:

	visitSum: aNode
		^ aNode rules inject: 0 into: [ :sum :each | sum + (self visit: each) ]

	visitNumber: aNode
		^ (aNode tokenNamed: 'INT') text asInteger

Then SumVisitor new visit: (grammar parse: '1 + 2') answers 3.

The name of a method is visit and the label of the alternative, its first letter in upper case. Without a label, or without such a method, it is visit and the name of the rule. A node that has no method goes to onRule:, which visits its children.
"
Class {
	#name : 'AntlrTreeVisitor',
	#superclass : 'Object',
	#instVars : [
		'methods'
	],
	#category : 'ANTLR-Runtime-Trees',
	#package : 'ANTLR-Runtime',
	#tag : 'Trees'
}

{ #category : 'double dispatch' }
AntlrTreeVisitor >> dispatch: aNode [

	^ methods tellAbout: aNode ifNone: [ self onRule: aNode ]
]

{ #category : 'initialization' }
AntlrTreeVisitor >> initialize [

	super initialize.
	methods := AntlrNodeMethods for: self prefix: 'visit'
]

{ #category : 'visiting' }
AntlrTreeVisitor >> onError: aLeaf [
	"The token does not belong there, or it was missing."

	^ nil
]

{ #category : 'visiting' }
AntlrTreeVisitor >> onRule: aNode [
	"aNode has no method of its own. Visit its children, and answer the result of the last one that is the node of a rule. So a rule such as '(' e ')' gives the result of e."

	| result |
	aNode children do: [ :each |
			| answer |
			answer := self visit: each.
			each isRule ifTrue: [ result := answer ] ].
	^ result
]

{ #category : 'visiting' }
AntlrTreeVisitor >> onToken: aLeaf [
	"A subclass can do something with the token."

	^ nil
]

{ #category : 'visiting' }
AntlrTreeVisitor >> visit: aTree [
	"Answer what the method for this node answers."

	^ aTree acceptVisitor: self
]
