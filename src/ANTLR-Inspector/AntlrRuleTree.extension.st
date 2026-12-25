Extension { #name : 'AntlrRuleTree' }

{ #category : '*ANTLR-Inspector' }
AntlrRuleTree >> hasError [

	^ error isNotNil
]

{ #category : '*ANTLR-Inspector' }
AntlrRuleTree >> inspectorName [
	"The label of the alternative says more than the rule alone."

	^ label ifNil: [ self ruleName ] ifNotNil: [
			  '{1} # {2}' format: {
					  self ruleName.
					  label } ]
]
