"
I am an alternative of a rule. I tell the node about it.

Internal representation
	number: my number in the rule, or nil when I am not an alternative of the rule itself
	label: my label, or nil
"
Class {
	#name : 'AntlrAlternativeStep',
	#superclass : 'AntlrSequenceStep',
	#instVars : [
		'number',
		'label'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrAlternativeStep >> label [

	^ label
]

{ #category : 'accessing' }
AntlrAlternativeStep >> label: anObject [

	label := anObject
]

{ #category : 'accessing' }
AntlrAlternativeStep >> number [

	^ number
]

{ #category : 'accessing' }
AntlrAlternativeStep >> number: anObject [

	number := anObject
]

{ #category : 'running' }
AntlrAlternativeStep >> runOn: aParser [

	| node |
	node := aParser context.
	number ifNotNil: [ node alternative: number ].
	label ifNotNil: [ node label: label ].
	super runOn: aParser
]
