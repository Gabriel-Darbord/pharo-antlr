"
I try a grammar. Write a text, choose the rule to begin with, and press Parse: the tree and the errors appear. Select an error to go to its place.

	(AntlrTrialPresenter on: grammar) open

Internal representation
	startRule: the list to choose the rule
	parseButton: reads the text
	trees: an AntlrTreePresenter, whose source can be changed here
	errors: the list of the errors
"
Class {
	#name : 'AntlrTrialPresenter',
	#superclass : 'SpPresenterWithModel',
	#instVars : [
		'startRule',
		'parseButton',
		'trees',
		'errors'
	],
	#category : 'ANTLR-Inspector-Presenters',
	#package : 'ANTLR-Inspector',
	#tag : 'Presenters'
}

{ #category : 'initialization' }
AntlrTrialPresenter >> connectPresenters [

	parseButton action: [ self parse ].
	trees source whenSubmitDo: [ self parse ].
	errors whenSelectedItemChangedDo: [ :error | error ifNotNil: [ self showPlaceOf: error ] ]
]

{ #category : 'layout' }
AntlrTrialPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 4;
				   add: startRule;
				   add: parseButton expand: false;
				   yourself)
		  expand: false;
		  add: (SpPanedLayout newTopToBottom
				   positionOfSlider: 70 percent;
				   add: trees;
				   add: errors;
				   yourself);
		  yourself
]

{ #category : 'accessing' }
AntlrTrialPresenter >> errors [

	^ errors
]

{ #category : 'initialization' }
AntlrTrialPresenter >> initializePresenters [

	startRule := self newDropList.
	startRule
		display: [ :rule | rule name ];
		help: 'The rule to begin with'.
	parseButton := self newButton.
	parseButton
		label: 'Parse';
		help: 'Make the tree of the text'.
	trees := self instantiate: AntlrTreePresenter.
	trees source
		beEditable;
		placeholder: 'Write a text for the grammar here'.
	errors := self newList
]

{ #category : 'initialization' }
AntlrTrialPresenter >> modelChanged [

	self updatePresenter
]

{ #category : 'actions' }
AntlrTrialPresenter >> parse [
	"The errors have a list here, so the tree is wanted with them."

	| parser |
	parser := self model parserOn: trees source text asString withUnixLineEndings.
	trees showTree: (parser parse: startRule selectedItem name).
	errors items: parser errors asArray
]

{ #category : 'accessing' }
AntlrTrialPresenter >> parseButton [

	^ parseButton
]

{ #category : 'actions' }
AntlrTrialPresenter >> showPlaceOf: anError [
	"Select the token that the parser did not want, or the character that the lexer could not read."

	| first |
	first := self startOf: anError.
	trees source selectionInterval: (first to: (anError offender ifNil: [ first ] ifNotNil: [ :token | token stop max: first ]))
]

{ #category : 'actions' }
AntlrTrialPresenter >> startOf: anError [
	"Answer the place in the source for the line and the column of an error."

	| lines |
	lines := trees source text asString withUnixLineEndings splitOn: Character lf.
	^ ((lines first: anError line - 1) sum: [ :each | each size + 1 ]) + anError column + 1
]

{ #category : 'accessing' }
AntlrTrialPresenter >> startRule [

	^ startRule
]

{ #category : 'accessing' }
AntlrTrialPresenter >> text: aString [

	trees source text: aString
]

{ #category : 'accessing' }
AntlrTrialPresenter >> trees [

	^ trees
]

{ #category : 'updating' }
AntlrTrialPresenter >> updatePresenter [

	self model ifNil: [ ^ self ].
	startRule items: self model parser rules.
	startRule selectFirst
]
