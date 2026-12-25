"
I collect the problems found in a grammar. The grammar is refused when I have an error.

Internal representation
	problems: the problems in the order they were found
"
Class {
	#name : 'AntlrProblemLog',
	#superclass : 'Object',
	#instVars : [
		'problems'
	],
	#category : 'ANTLR-Grammar-Reading',
	#package : 'ANTLR-Grammar',
	#tag : 'Reading'
}

{ #category : 'adding' }
AntlrProblemLog >> add: aCode isWarning: aBoolean at: aToken message: aString [
	"aToken may be nil for a problem that has no place. A combined grammar is checked in two parts, so the same problem can come twice."

	| problem |
	problem := AntlrProblem new
		           code: aCode;
		           isWarning: aBoolean;
		           messageText: aString;
		           yourself.
	aToken ifNotNil: [
			problem
				sourceName: aToken sourceName;
				line: aToken line;
				column: aToken column ].
	(problems includes: problem) ifFalse: [ problems add: problem ]
]

{ #category : 'adding' }
AntlrProblemLog >> error: aCode at: aToken message: aString [

	self
		add: aCode
		isWarning: false
		at: aToken
		message: aString
]

{ #category : 'accessing' }
AntlrProblemLog >> errors [

	^ problems reject: [ :each | each isWarning ]
]

{ #category : 'testing' }
AntlrProblemLog >> hasErrors [

	^ problems anySatisfy: [ :each | each isWarning not ]
]

{ #category : 'initialization' }
AntlrProblemLog >> initialize [

	super initialize.
	problems := OrderedCollection new
]

{ #category : 'accessing' }
AntlrProblemLog >> problems [

	^ problems
]

{ #category : 'signalling' }
AntlrProblemLog >> signalErrors [
	"Refuse the grammar when it has an error."

	self hasErrors ifTrue: [
			AntlrGrammarError new
				problems: problems;
				signal ]
]

{ #category : 'adding' }
AntlrProblemLog >> warning: aCode at: aToken message: aString [

	self
		add: aCode
		isWarning: true
		at: aToken
		message: aString
]

{ #category : 'accessing' }
AntlrProblemLog >> warnings [

	^ problems select: [ :each | each isWarning ]
]
