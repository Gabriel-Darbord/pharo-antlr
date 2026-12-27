"
I am a piece of a rule that a parser can run. The steps of a rule are a tree that has the form of the rule in the grammar.
"
Class {
	#name : 'AntlrStep',
	#superclass : 'Object',
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'running' }
AntlrStep >> runOn: aParser [
	"Do my work with the next tokens of aParser. An element answers what a label for it stands for."

	^ self subclassResponsibility
]
