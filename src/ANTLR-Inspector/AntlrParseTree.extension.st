Extension { #name : 'AntlrParseTree' }

{ #category : '*ANTLR-Inspector' }
AntlrParseTree >> hasError [

	^ self isError
]

{ #category : '*ANTLR-Inspector' }
AntlrParseTree >> inspectionTree: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Tree'>
	^ AntlrTreePresenter on: self
]

{ #category : '*ANTLR-Inspector' }
AntlrParseTree >> inspectorName [
	"Answer how a table names me."

	^ self subclassResponsibility
]

{ #category : '*ANTLR-Inspector' }
AntlrParseTree >> inspectorText [
	"Answer my text on one short line."

	^ (self sourceText contractTo: 60) copyReplaceAll: String lf with: ' '
]
