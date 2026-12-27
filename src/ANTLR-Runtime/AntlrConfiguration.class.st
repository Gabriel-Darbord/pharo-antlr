"
I say that a prediction can be at one state of the network, for one alternative. Many of us together are what a prediction knows after some tokens.

Internal representation
	state: the state of the network
	alternative: the number of the alternative, from 1
	stack: the rules that were called since the decision, or all of them in full context
	condition: what must be true for this
	outerDepth: how many rules I have left beyond the one of the decision
	isFilterExempt: whether the precedence filter must leave me, because I left the left-recursive rule and came back
"
Class {
	#name : 'AntlrConfiguration',
	#superclass : 'Object',
	#instVars : [
		'state',
		'alternative',
		'stack',
		'condition',
		'outerDepth',
		'isFilterExempt'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'accessing' }
AntlrConfiguration >> alternative [

	^ alternative
]

{ #category : 'accessing' }
AntlrConfiguration >> alternative: anObject [

	alternative := anObject
]

{ #category : 'copying' }
AntlrConfiguration >> at: aState [

	^ self shallowCopy
		  state: aState;
		  yourself
]

{ #category : 'copying' }
AntlrConfiguration >> at: aState condition: aCondition [

	^ self shallowCopy
		  state: aState;
		  condition: aCondition;
		  yourself
]

{ #category : 'copying' }
AntlrConfiguration >> at: aState stack: aStack [

	^ self shallowCopy
		  state: aState;
		  stack: aStack;
		  yourself
]

{ #category : 'accessing' }
AntlrConfiguration >> condition [

	^ condition
]

{ #category : 'accessing' }
AntlrConfiguration >> condition: anObject [

	condition := anObject
]

{ #category : 'testing' }
AntlrConfiguration >> endsDecisionRule [
	"Answer whether the rule of the decision can end here."

	^ self hasLeftDecisionRule or: [ state isRuleStop and: [ stack hasRoot ] ]
]

{ #category : 'testing' }
AntlrConfiguration >> hasLeftDecisionRule [

	^ outerDepth > 0
]

{ #category : 'accessing' }
AntlrConfiguration >> isFilterExempt [

	^ isFilterExempt
]

{ #category : 'accessing' }
AntlrConfiguration >> isFilterExempt: anObject [

	isFilterExempt := anObject
]

{ #category : 'comparing' }
AntlrConfiguration >> isSameAs: aConfiguration [
	"As in ANTLR, it does not count here whether I have left the rule of the decision. AntlrPredictionState tells what this means."

	^ stack == aConfiguration stack and: [
			  state == aConfiguration state and: [
					  alternative = aConfiguration alternative and: [
						  condition == aConfiguration condition and: [ isFilterExempt == aConfiguration isFilterExempt ] ] ] ]
]

{ #category : 'accessing' }
AntlrConfiguration >> key [
	"Answer a number that stands for all but my stack."

	^ ((condition number bitShift: 20) + state number bitShift: 12) + alternative
]

{ #category : 'accessing' }
AntlrConfiguration >> keyAt: aDepth [
	"Answer a number that stands for all but my stack, for a depth from -2 on."

	^ ((self key bitShift: 1) + (isFilterExempt
		    ifTrue: [ 1 ]
		    ifFalse: [ 0 ]) bitShift: 1) + (outerDepth min: 1) + (aDepth + 2 bitShift: 52)
]

{ #category : 'copying' }
AntlrConfiguration >> leaveRuleTo: aState isFilterExempt: aBoolean [
	"Go on after a call to the rule of the decision, wherever it is."

	^ self shallowCopy
		  state: aState;
		  outerDepth: outerDepth + 1;
		  isFilterExempt: (isFilterExempt or: [ aBoolean ]);
		  yourself
]

{ #category : 'comparing' }
AntlrConfiguration >> merge: aConfiguration with: aStackMerger [
	"aConfiguration differs from me only by its stack. Answer whether mine has grown."

	| merged |
	merged := aStackMerger merge: stack with: aConfiguration stack.
	outerDepth := outerDepth max: aConfiguration outerDepth.
	aConfiguration isFilterExempt ifTrue: [ isFilterExempt := true ].
	merged == stack ifTrue: [ ^ false ].
	stack := merged.
	^ true
]

{ #category : 'accessing' }
AntlrConfiguration >> outerDepth [

	^ outerDepth
]

{ #category : 'accessing' }
AntlrConfiguration >> outerDepth: anObject [

	outerDepth := anObject
]

{ #category : 'printing' }
AntlrConfiguration >> printOn: aStream [

	aStream
		<< '(';
		print: state number;
		<< ',';
		print: alternative;
		<< ',[';
		print: stack;
		<< ']'.
	condition isNone ifFalse: [
			aStream
				<< ',';
				print: condition ].
	outerDepth > 0 ifTrue: [
			aStream
				<< ',up=';
				print: outerDepth ].
	aStream << ')'
]

{ #category : 'accessing' }
AntlrConfiguration >> stack [

	^ stack
]

{ #category : 'accessing' }
AntlrConfiguration >> stack: anObject [

	stack := anObject
]

{ #category : 'accessing' }
AntlrConfiguration >> state [

	^ state
]

{ #category : 'accessing' }
AntlrConfiguration >> state: anObject [

	state := anObject
]

{ #category : 'initialization' }
AntlrConfiguration >> state: aState alternative: anInteger stack: aStack condition: aCondition [

	state := aState.
	alternative := anInteger.
	stack := aStack.
	condition := aCondition.
	outerDepth := 0.
	isFilterExempt := false
]
