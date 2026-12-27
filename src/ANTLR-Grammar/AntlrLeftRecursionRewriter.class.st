"
I rewrite a rule that begins by calling itself.

The alternatives that do not begin with the rule are its primary ones. The others extend, in a loop, what was read so far. A precedence predicate guards each of them: an alternative that comes first in the grammar binds more tightly, and one with the option assoc=right lets its last operand be of the same precedence.
"
Class {
	#name : 'AntlrLeftRecursionRewriter',
	#superclass : 'Object',
	#instVars : [
		'rule',
		'log',
		'primaries',
		'binaries',
		'suffixes'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'testing' }
AntlrLeftRecursionRewriter >> isLeftRecursive: anAlternative in: aRule [

	^ anAlternative elements isNotEmpty and: [ anAlternative elements first unlabeled isCallByNameTo: aRule name ]
]

{ #category : 'testing' }
AntlrLeftRecursionRewriter >> isRightAssociative: anAlternative [

	| value |
	value := anAlternative options at: 'assoc' ifAbsent: [ ^ false ].
	(#( 'left' 'right' ) includes: value text) ifFalse: [
		log warning: 84 at: value message: ('assoc is left or right, not {1}' format: { value text }) ].
	^ value text = 'right'
]

{ #category : 'accessing' }
AntlrLeftRecursionRewriter >> log: aLog [

	log := aLog
]

{ #category : 'rewriting' }
AntlrLeftRecursionRewriter >> newBlock [
	"Answer ( primary | ... ) ( {precedence}? operator | ... )*. The empty action before the first primary alternative has no effect. It is there because ANTLR puts one there too, and it gives the states of the network the same numbers."

	| action loop block |
	action := AntlrActionNode new.
	action
		token: rule token;
		text: ''.
	primaries first elements: { action } , primaries first elements.
	loop := AntlrStarNode new.
	loop
		token: rule token;
		block: (self newBlockOf: binaries , suffixes).
	block := loop asBlockFrom: rule block token.
	block alternatives first elements addFirst: (self newBlockOf: primaries).
	^ block
]

{ #category : 'rewriting' }
AntlrLeftRecursionRewriter >> newBlockOf: alternatives [

	^ AntlrBlockNode new
		  token: rule block token;
		  alternatives: alternatives;
		  yourself
]

{ #category : 'rewriting' }
AntlrLeftRecursionRewriter >> operatorFrom: anAlternative precedence: anInteger [

	| predicate |
	predicate := AntlrPrecedenceNode new.
	predicate
		token: anAlternative token;
		precedence: anInteger.
	^ AntlrOperatorAlternativeNode new
		  token: anAlternative token;
		  label: anAlternative label;
		  options: anAlternative options;
		  leftOperand: anAlternative elements first;
		  elements: { predicate } , anAlternative elements allButFirst;
		  yourself
]

{ #category : 'rewriting' }
AntlrLeftRecursionRewriter >> rewrite: aRule [
	"Rewrite the rule when one of its alternatives begins with a call to it."

	(aRule alternatives anySatisfy: [ :each | self isLeftRecursive: each in: aRule ]) ifFalse: [ ^ self ].
	rule := aRule.
	self sortAlternatives.
	(binaries isEmpty and: [ suffixes isEmpty ]) ifTrue: [
			^ log
				  error: 169
				  at: rule token
				  message: ('the rule {1} begins by calling itself in a way that cannot be rewritten' format: { rule name }) ].
	primaries ifEmpty: [
			^ log
				  error: 147
				  at: rule token
				  message: ('every alternative of the rule {1} begins by calling the rule: one must not' format: { rule name }) ].
	rule
		isLeftRecursive: true;
		block: self newBlock
]

{ #category : 'rewriting' }
AntlrLeftRecursionRewriter >> rewriteAll: rules [

	rules do: [ :each | self rewrite: each ]
]

{ #category : 'rewriting' }
AntlrLeftRecursionRewriter >> sort: anAlternative number: anIndex [
	"The earlier an alternative stands, the more tightly it binds."

	| precedence last begins ends |
	precedence := rule alternatives size - anIndex + 1.
	last := anAlternative elements findLast: [ :each | each isEmptyMatch not ].
	begins := anAlternative elements size > 1 and: [ anAlternative elements first isCallTo: rule name ].
	ends := last > 1 and: [ (anAlternative elements at: last) isCallTo: rule name ].
	ends ifTrue: [
			(anAlternative elements at: last) unlabeled precedence: ((begins and: [ (self isRightAssociative: anAlternative) not ])
					 ifTrue: [ precedence + 1 ]
					 ifFalse: [ precedence ]) ].
	begins ifFalse: [ ^ primaries add: anAlternative ].
	(ends
		 ifTrue: [ binaries ]
		 ifFalse: [ suffixes ]) add: (self operatorFrom: anAlternative precedence: precedence)
]

{ #category : 'rewriting' }
AntlrLeftRecursionRewriter >> sortAlternatives [
	"An alternative that begins and ends with the rule is a binary operator, one that only begins with it is a suffix. The others are primary."

	primaries := OrderedCollection new.
	binaries := OrderedCollection new.
	suffixes := OrderedCollection new.
	rule alternatives doWithIndex: [ :each :index | self sort: each number: index ]
]
