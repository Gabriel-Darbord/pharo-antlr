Extension { #name : 'AntlrGrammar' }

{ #category : '*ANTLR-Inspector' }
AntlrGrammar >> allRules [
	"Answer the rules as they are written in the grammar, those of the parser first."

	^ {
		  parser.
		  lexer } flatCollect: [ :part | part ifNil: [ #(  ) ] ifNotNil: [ part rules ] ]
]

{ #category : '*ANTLR-Inspector' }
AntlrGrammar >> inspectionRules: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Rules'>
	^ AntlrRulesPresenter on: self
]

{ #category : '*ANTLR-Inspector' }
AntlrGrammar >> inspectionTrial: aBuilder [

	<inspectorPresentationOrder: 1 title: 'Try'>
	^ AntlrTrialPresenter on: self
]

{ #category : '*ANTLR-Inspector' }
AntlrGrammar >> inspectionTrialContext: aContext [
	"A lexer grammar cannot parse."

	aContext active: parser isNotNil
]
