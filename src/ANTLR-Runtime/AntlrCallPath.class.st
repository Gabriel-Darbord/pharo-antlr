"
I am the innermost calls around a decision, as many of them as it took to decide. What is below them is unknown.

Most decisions that need the rules around them need only one or two of these. What is learnt with two calls is true for all the places in a text with the same two calls, whatever is around them. So a prediction begins with an empty path, and takes a longer one only when it comes to the unknown.

Internal representation
	stack: the calls as an AntlrStack
	returnStates: the numbers of the states to return to, the innermost one first
	caches: a Dictionary from a decision and a precedence to an AntlrDecisionCache
	longerPaths: a Dictionary from the number of a state to the path with one call more
"
Class {
	#name : 'AntlrCallPath',
	#superclass : 'Object',
	#instVars : [
		'stack',
		'returnStates',
		'caches',
		'longerPaths'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'accessing' }
AntlrCallPath >> cacheAt: aKey ifAbsentPut: aBlock [

	^ caches at: aKey ifAbsentPut: aBlock
]

{ #category : 'initialization' }
AntlrCallPath >> initialize [

	super initialize.
	returnStates := #(  ).
	caches := Dictionary new.
	longerPaths := Dictionary new
]

{ #category : 'private' }
AntlrCallPath >> newPathTo: aStateNumber in: aStackMerger [

	| states longer |
	states := aStateNumber ifNil: [ returnStates ] ifNotNil: [ returnStates copyWith: aStateNumber ].
	longer := aStateNumber ifNil: [ aStackMerger root ] ifNotNil: [ aStackMerger unknown ].
	states reverseDo: [ :each | longer := longer pushReturnTo: each ].
	^ self class new
		  stack: longer returnStates: states;
		  yourself
]

{ #category : 'accessing' }
AntlrCallPath >> pathTo: aStateNumber in: aStackMerger [
	"Answer the path that knows one more call. The number is nil when there is no more call: then the path knows everything."

	^ longerPaths at: aStateNumber ifAbsentPut: [ self newPathTo: aStateNumber in: aStackMerger ]
]

{ #category : 'accessing' }
AntlrCallPath >> stack [

	^ stack
]

{ #category : 'initialization' }
AntlrCallPath >> stack: aStack returnStates: aCollection [

	stack := aStack.
	returnStates := aCollection
]
