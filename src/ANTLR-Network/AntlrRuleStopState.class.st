"
I am the state where a rule ends. Each of my transitions goes back to a place that called the rule.
"
Class {
	#name : 'AntlrRuleStopState',
	#superclass : 'AntlrState',
	#category : 'ANTLR-Network-States',
	#package : 'ANTLR-Network',
	#tag : 'States'
}

{ #category : 'testing' }
AntlrRuleStopState >> isRuleStop [

	^ true
]

{ #category : 'accessing' }
AntlrRuleStopState >> typeCode [

	^ 7
]
