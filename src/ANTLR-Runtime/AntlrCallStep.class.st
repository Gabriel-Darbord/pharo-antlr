"
I run another rule, and answer its node.

Internal representation
	rule: the rule
	precedence: the lowest precedence that its operators may have
	arguments: a block that answers the arguments, or nil
"
Class {
	#name : 'AntlrCallStep',
	#superclass : 'AntlrElementStep',
	#instVars : [
		'rule',
		'precedence',
		'arguments'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrCallStep >> arguments [

	^ arguments
]

{ #category : 'accessing' }
AntlrCallStep >> arguments: anObject [

	arguments := anObject
]

{ #category : 'accessing' }
AntlrCallStep >> precedence [

	^ precedence
]

{ #category : 'accessing' }
AntlrCallStep >> precedence: anObject [

	precedence := anObject
]

{ #category : 'accessing' }
AntlrCallStep >> rule [

	^ rule
]

{ #category : 'accessing' }
AntlrCallStep >> rule: anObject [

	rule := anObject
]

{ #category : 'running' }
AntlrCallStep >> runOn: aParser [

	| values |
	values := arguments ifNotNil: [ arguments cull: aParser cull: aParser context ].
	aParser state: state.
	^ rule runOn: aParser precedence: precedence with: values
]
