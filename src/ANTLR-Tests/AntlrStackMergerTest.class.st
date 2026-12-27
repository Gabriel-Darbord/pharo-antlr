"
I test how stacks of calls are put together.
"
Class {
	#name : 'AntlrStackMergerTest',
	#superclass : 'TestCase',
	#instVars : [
		'merger'
	],
	#category : 'ANTLR-Tests-Runtime',
	#package : 'ANTLR-Tests',
	#tag : 'Runtime'
}

{ #category : 'running' }
AntlrStackMergerTest >> setUp [

	super setUp.
	merger := AntlrStackMerger new
]

{ #category : 'helpers' }
AntlrStackMergerTest >> stack: numbers [
	"The last number is the top."

	^ numbers inject: merger root into: [ :stack :each | stack pushReturnTo: each ]
]

{ #category : 'tests' }
AntlrStackMergerTest >> testDifferentTops [

	self assert: (merger merge: (self stack: #( 1 3 )) with: (self stack: #( 1 2 ))) printString equals: '[2 1 $, 3 1 $]'
]

{ #category : 'tests' }
AntlrStackMergerTest >> testEqualStacksAreTheSame [

	self assert: (self stack: #( 1 2 )) identicalTo: (self stack: #( 1 2 )).
	self
		assert: (merger merge: (self stack: #( 1 2 )) with: (self stack: #( 1 3 )))
		identicalTo: (merger merge: (self stack: #( 1 3 )) with: (self stack: #( 1 2 )))
]

{ #category : 'tests' }
AntlrStackMergerTest >> testRootInFullContext [

	merger isRootWildcard: false.
	self assert: (merger merge: merger root with: (self stack: #( 1 ))) printString equals: '[1 $, $]'
]

{ #category : 'tests' }
AntlrStackMergerTest >> testRootStandsForAll [
	"Without the rules around a decision, an empty stack means any stack."

	self assert: (merger merge: merger root with: (self stack: #( 1 ))) identicalTo: merger root
]

{ #category : 'tests' }
AntlrStackMergerTest >> testSameTop [

	self assert: (merger merge: (self stack: #( 1 9 )) with: (self stack: #( 2 9 ))) printString equals: '9 [1 $, 2 $]'
]

{ #category : 'tests' }
AntlrStackMergerTest >> testUnknown [

	merger isRootWildcard: false.
	self assert: (merger unknown pushReturnTo: 4) printString equals: '4 ?'.
	self assert: (merger merge: merger unknown with: (merger unknown pushReturnTo: 4)) hasUnknown.
	self deny: (merger unknown pushReturnTo: 4) hasUnknown
]
