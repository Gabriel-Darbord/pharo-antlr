"
I go on only when a predicate is true.

Internal representation
	index: the number of the predicate in the grammar, from 0
	text: the code of the predicate, for the message
	message: the message that the grammar gives in the option fail, or nil
"
Class {
	#name : 'AntlrPredicateStep',
	#superclass : 'AntlrElementStep',
	#instVars : [
		'index',
		'text',
		'message'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrPredicateStep >> index [

	^ index
]

{ #category : 'accessing' }
AntlrPredicateStep >> index: anObject [

	index := anObject
]

{ #category : 'accessing' }
AntlrPredicateStep >> message [

	^ message
]

{ #category : 'accessing' }
AntlrPredicateStep >> message: anObject [

	message := anObject
]

{ #category : 'running' }
AntlrPredicateStep >> runOn: aParser [

	aParser state: state.
	(aParser testPredicate: index in: aParser context) ifFalse: [
			AntlrFailedPredicate new
				parser: aParser text: text message: (message ifNotNil: [ message cull: aParser cull: aParser context ]);
				signal ]
]

{ #category : 'accessing' }
AntlrPredicateStep >> text [

	^ text
]

{ #category : 'accessing' }
AntlrPredicateStep >> text: anObject [

	text := anObject
]
