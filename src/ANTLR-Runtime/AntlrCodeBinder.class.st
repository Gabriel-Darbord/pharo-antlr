"
I find the block for each piece of code of a grammar. The log gets an error for each piece that has no block, so a grammar never runs without the code it needs.
"
Class {
	#name : 'AntlrCodeBinder',
	#superclass : 'AntlrNodeVisitor',
	#instVars : [
		'code',
		'log',
		'rule',
		'predicates',
		'actions',
		'arguments'
	],
	#category : 'ANTLR-Runtime-Embedded Code',
	#package : 'ANTLR-Runtime',
	#tag : 'Embedded Code'
}

{ #category : 'visiting' }
AntlrCodeBinder >> actionAs: aKind number: anIndex for: aNode [
	"Answer the block of an action, or nil when it does nothing."

	(aNode text allSatisfy: [ :each | each isSeparator ]) ifTrue: [ ^ code blockAs: aKind number: anIndex of: rule name ].
	code isIgnoringActions ifTrue: [ ^ code blockAs: aKind number: anIndex of: rule name ].
	^ self
		  blockAs: aKind
		  number: anIndex
		  at: aNode token
		  text: aNode text
]

{ #category : 'accessing' }
AntlrCodeBinder >> actions [

	^ actions
]

{ #category : 'accessing' }
AntlrCodeBinder >> actions: anObject [

	actions := anObject
]

{ #category : 'accessing' }
AntlrCodeBinder >> arguments [

	^ arguments
]

{ #category : 'accessing' }
AntlrCodeBinder >> arguments: anObject [

	arguments := anObject
]

{ #category : 'visiting' }
AntlrCodeBinder >> bind: aCompiledGrammar [

	aCompiledGrammar rules do: [ :each | self visit: each ]
]

{ #category : 'visiting' }
AntlrCodeBinder >> blockAs: aKind number: anIndex at: aToken text: aString [
	"Answer the block for a piece of code, or report that there is none."

	^ (code blockAs: aKind number: anIndex of: rule name) ifNil: [
			  log error: nil at: aToken message: ('the {1} of the rule {2} has no block in Pharo: \{{3}\}' format: {
						   (anIndex ifNil: [ aKind ] ifNotNil: [
								    '{1} {2}' format: {
										    aKind.
										    anIndex } ]).
						   rule name.
						   aString }).
			  nil ]
]

{ #category : 'visiting' }
AntlrCodeBinder >> classFor: aCompiledGrammar given: aClass default: aDefaultClass [
	"The members of a grammar can change how the lexer or the parser works, so somebody has to say that there is a class for them."

	aClass ifNotNil: [ ^ aClass ].
	aCompiledGrammar options
		at: 'superClass'
		ifPresent: [ :token |
		self missClassOf: aCompiledGrammar at: token because: ('the option superClass = {1}' format: { token text }) ].
	aCompiledGrammar namedActions keysAndValuesDo: [ :name :action |
			(name endsWith: 'members') ifTrue: [
				self missClassOf: aCompiledGrammar at: action token because: ('the code @{1}' format: { name }) ] ].
	^ aDefaultClass
]

{ #category : 'accessing' }
AntlrCodeBinder >> code [

	^ code
]

{ #category : 'accessing' }
AntlrCodeBinder >> code: anObject [

	code := anObject
]

{ #category : 'initialization' }
AntlrCodeBinder >> initialize [

	super initialize.
	predicates := Dictionary new.
	actions := Dictionary new.
	arguments := IdentityDictionary new
]

{ #category : 'accessing' }
AntlrCodeBinder >> log [

	^ log
]

{ #category : 'accessing' }
AntlrCodeBinder >> log: anObject [

	log := anObject
]

{ #category : 'visiting' }
AntlrCodeBinder >> missClassOf: aCompiledGrammar at: aToken because: aString [

	| selector |
	selector := aCompiledGrammar network isLexer
		            ifTrue: [ 'lexerClass:' ]
		            ifFalse: [ 'parserClass:' ].
	log error: nil at: aToken message: ('{1} needs a class in Pharo: give one with {2}' format: {
				 aString.
				 selector })
]

{ #category : 'accessing' }
AntlrCodeBinder >> predicates [

	^ predicates
]

{ #category : 'accessing' }
AntlrCodeBinder >> predicates: anObject [

	predicates := anObject
]

{ #category : 'accessing' }
AntlrCodeBinder >> rule [

	^ rule
]

{ #category : 'accessing' }
AntlrCodeBinder >> rule: anObject [

	rule := anObject
]

{ #category : 'visiting' }
AntlrCodeBinder >> visitAction: anAction [
	"The empty action that a left-recursive rule gets has no number. The actions of a fragment never run."

	(anAction sourceIndex isNil or: [ rule isFragment ]) ifTrue: [ ^ self ].
	actions at: anAction index put: (self actionAs: #action number: anAction sourceIndex for: anAction)
]

{ #category : 'visiting' }
AntlrCodeBinder >> visitPredicate: aPredicate [

	predicates at: aPredicate index put: (self
			 blockAs: #predicate
			 number: aPredicate sourceIndex
			 at: aPredicate token
			 text: aPredicate text)
]

{ #category : 'visiting' }
AntlrCodeBinder >> visitRule: aRule [

	rule := aRule.
	super visitRule: aRule
]

{ #category : 'visiting' }
AntlrCodeBinder >> visitRuleCall: aCall [

	aCall arguments ifNil: [ ^ self ].
	arguments at: aCall put: (self
			 blockAs: #arguments
			 number: aCall argumentsIndex
			 at: aCall token
			 text: aCall arguments)
]
