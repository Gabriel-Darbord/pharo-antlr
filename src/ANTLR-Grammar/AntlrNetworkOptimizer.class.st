"
I merge the neighbouring alternatives of a lexer that match one symbol into one set, and number the states again.
"
Class {
	#name : 'AntlrNetworkOptimizer',
	#superclass : 'Object',
	#instVars : [
		'network',
		'log'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'optimizing' }
AntlrNetworkOptimizer >> add: aLabelSet to: aSet [

	aLabelSet intervalsDo: [ :first :last |
			(aSet intersects: (AntlrIntervalSet from: first to: last)) ifTrue: [
					log
						warning: 180
						at: nil
						message: ('two alternatives of one block match characters of {1}' format: { (AntlrCharacterRange from: first to: last) }) ] ].
	aSet addAll: aLabelSet
]

{ #category : 'testing' }
AntlrNetworkOptimizer >> isMergeable: aTransition [
	"Answer whether the alternative matches one symbol and then ends."

	| transition |
	(aTransition isPlainEpsilon and: [ aTransition target transitions size = 1 ]) ifFalse: [ ^ false ].
	transition := aTransition target firstTransition.
	^ transition target isBlockEnd and: [ transition canBeMerged ]
]

{ #category : 'accessing' }
AntlrNetworkOptimizer >> log: aLog [

	log := aLog
]

{ #category : 'optimizing' }
AntlrNetworkOptimizer >> mergeAlternativesOf: aState [
	"Merge the neighbours, from the last alternative to the first one."

	| last |
	last := aState transitions size.
	[ last > 0 ] whileTrue: [
			| first |
			first := last + 1.
			[ first > 1 and: [ self isMergeable: (aState transitions at: first - 1) ] ] whileTrue: [ first := first - 1 ].
			first < last ifTrue: [ self mergeAlternativesOf: aState from: first to: last ].
			last := first min: last.
			last := last - 1 ]
]

{ #category : 'optimizing' }
AntlrNetworkOptimizer >> mergeAlternativesOf: aState from: first to: last [

	| states set |
	states := (aState transitions copyFrom: first to: last) collect: [ :each | each target ].
	set := AntlrIntervalSet new.
	states do: [ :each | self add: each firstTransition labelSet to: set ].
	states first transitions: { (AntlrTransition to: states first firstTransition target matching: set) }.
	states allButFirst do: [ :each | network removeState: each ].
	aState transitions: (aState transitions first: first) , (aState transitions allButFirst: last)
]

{ #category : 'optimizing' }
AntlrNetworkOptimizer >> optimize: aNetwork [

	network := aNetwork.
	network decisions do: [ :each | self mergeAlternativesOf: each ]
]
