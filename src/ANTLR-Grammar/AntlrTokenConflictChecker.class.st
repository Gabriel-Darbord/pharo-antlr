"
I warn about the rules of a lexer that can never match, because an earlier rule of the same mode matches the same literal.

	AntlrTokenConflictChecker new
		log: aProblemLog;
		check: aCollectionOfRules
"
Class {
	#name : 'AntlrTokenConflictChecker',
	#superclass : 'Object',
	#instVars : [
		'log'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'checking' }
AntlrTokenConflictChecker >> check: aCollection [
	"The rules that a combined grammar gets for its literals always come first, so that they do not count."

	| owners |
	owners := Dictionary new.
	aCollection
		reject: [ :each | each isImplicit ]
		thenDo: [ :each | self check: each against: (owners at: each modeName ifAbsentPut: [ Dictionary new ]) ]
]

{ #category : 'checking' }
AntlrTokenConflictChecker >> check: aRule against: aDictionary [
	"aDictionary holds the first rule for each literal. The literals of a fragment only count inside it."

	| owners |
	owners := aRule isFragment
		          ifTrue: [ Dictionary new ]
		          ifFalse: [ aDictionary ].
	(self literalsOf: aRule) do: [ :literal |
		owners
			at: literal
			ifPresent: [ :first | self report: literal of: aRule after: first ]
			ifAbsent: [ owners at: literal put: aRule ] ]
]

{ #category : 'checking' }
AntlrTokenConflictChecker >> literalsOf: aRule [
	"Answer the texts of the alternatives that are only made of literals."

	| alternatives |
	alternatives := aRule alternatives select: [ :each |
		                each elements isNotEmpty and: [ each elements allSatisfy: [ :element | element isLiteral ] ] ].
	^ alternatives collect: [ :each |
			  String streamContents: [ :stream |
				  each elements do: [ :element | stream << (element text copyFrom: 2 to: element text size - 1) ] ] ]
]

{ #category : 'accessing' }
AntlrTokenConflictChecker >> log: aLog [

	log := aLog
]

{ #category : 'checking' }
AntlrTokenConflictChecker >> report: aLiteral of: aRule after: anotherRule [

	log warning: 184 at: aRule token message: ('the rule {1} never matches ''{2}'': the rule {3} comes first' format: {
				 aRule name.
				 aLiteral.
				 anotherRule name })
]
