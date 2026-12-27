"
I show the rules of a grammar, first those of the parser and then those of the lexer. Select a rule to read it as it is written in the grammar.

	(AntlrRulesPresenter on: grammar) open

Internal representation
	rules: the list of the rules
	source: the text of the selected rule
"
Class {
	#name : 'AntlrRulesPresenter',
	#superclass : 'SpPresenterWithModel',
	#instVars : [
		'rules',
		'source'
	],
	#category : 'ANTLR-Inspector-Presenters',
	#package : 'ANTLR-Inspector',
	#tag : 'Presenters'
}

{ #category : 'initialization' }
AntlrRulesPresenter >> connectPresenters [

	rules whenSelectedItemChangedDo: [ :rule | source text: (rule ifNil: [ '' ] ifNotNil: [ rule sourceText ]) ]
]

{ #category : 'layout' }
AntlrRulesPresenter >> defaultLayout [

	^ SpPanedLayout newLeftToRight
		  add: rules;
		  add: source;
		  yourself
]

{ #category : 'initialization' }
AntlrRulesPresenter >> initializePresenters [

	rules := self newTable.
	rules
		addColumn: (SpStringTableColumn title: 'Rule' evaluated: [ :rule | rule name ]);
		addColumn: (SpStringTableColumn title: 'Kind' evaluated: [ :rule | self kindOf: rule ]);
		beResizable;
		enableSearch.
	source := self newText.
	source beNotEditable
]

{ #category : 'accessing' }
AntlrRulesPresenter >> kindOf: aRule [

	aRule isLexerRule ifFalse: [ ^ 'parser' ].
	aRule isFragment ifTrue: [ ^ 'fragment' ].
	^ aRule modeName = 'DEFAULT_MODE'
		  ifTrue: [ 'lexer' ]
		  ifFalse: [ 'lexer, ' , aRule modeName ]
]

{ #category : 'initialization' }
AntlrRulesPresenter >> modelChanged [

	self updatePresenter
]

{ #category : 'accessing' }
AntlrRulesPresenter >> rules [

	^ rules
]

{ #category : 'accessing' }
AntlrRulesPresenter >> source [

	^ source
]

{ #category : 'updating' }
AntlrRulesPresenter >> updatePresenter [

	self model ifNil: [ ^ self ].
	rules items: self model allRules.
	rules selectFirst
]
