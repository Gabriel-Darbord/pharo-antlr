"
I make the stacks of predictions. Equal stacks are the same object, so they are compared by identity.

	merger := AntlrStackMerger new.
	merger merge: (merger root pushReturnTo: 3) with: (merger root pushReturnTo: 5)

An empty stack means one of two things. In a prediction without context it stands for any stack, so it swallows what is merged with it. In full context it is the end of the first rule, and it is kept beside the others.

Internal representation
	root: the empty stack
	isRootWildcard: whether the empty stack stands for any stack
	merged: the stacks with more than one top
	results: what I answered, by the numbers of the two stacks
	count: how many stacks have a number
"
Class {
	#name : 'AntlrStackMerger',
	#superclass : 'Object',
	#instVars : [
		'root',
		'isRootWildcard',
		'merged',
		'results',
		'count',
		'unknown'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'accessing' }
AntlrStackMerger >> count [

	^ count
]

{ #category : 'accessing' }
AntlrStackMerger >> count: anObject [

	count := anObject
]

{ #category : 'merging' }
AntlrStackMerger >> forgetResults [
	"What two stacks give is worth remembering only while a prediction is computed."

	results isEmpty ifFalse: [ results := AntlrNumberMap new ]
]

{ #category : 'initialization' }
AntlrStackMerger >> initialize [

	super initialize.
	root := AntlrStack root.
	unknown := AntlrStack unknown.
	isRootWildcard := true.
	merged := Set new.
	results := AntlrNumberMap new.
	count := 0
]

{ #category : 'accessing' }
AntlrStackMerger >> isRootWildcard [

	^ isRootWildcard
]

{ #category : 'accessing' }
AntlrStackMerger >> isRootWildcard: aBoolean [

	isRootWildcard := aBoolean
]

{ #category : 'private' }
AntlrStackMerger >> join: aStack with: anotherStack [
	"Go through the tops of both in the order of their return states. Where they are the same, merge what is below."

	| states parents one other |
	states := OrderedCollection new: aStack size + anotherStack size.
	parents := OrderedCollection new: aStack size + anotherStack size.
	one := other := 1.
	[ one <= aStack size or: [ other <= anotherStack size ] ] whileTrue: [
			| state otherState |
			state := aStack returnStateAt: one.
			otherState := anotherStack returnStateAt: other.
			states addLast: (state min: otherState).
			state = otherState
				ifTrue: [
						parents addLast: (self mergeParent: (aStack parentAt: one) with: (anotherStack parentAt: other)).
						one := one + 1.
						other := other + 1 ]
				ifFalse: [
						state < otherState
							ifTrue: [
									parents addLast: (aStack parentAt: one).
									one := one + 1 ]
							ifFalse: [
									parents addLast: (anotherStack parentAt: other).
									other := other + 1 ] ] ].
	^ self stackWith: states asArray over: parents asArray
]

{ #category : 'merging' }
AntlrStackMerger >> merge: aStack with: anotherStack [
	"Answer the stack that has the paths of both."

	| one other key |
	aStack == anotherStack ifTrue: [ ^ aStack ].
	isRootWildcard ifTrue: [
			aStack isRoot ifTrue: [ ^ aStack ].
			anotherStack isRoot ifTrue: [ ^ anotherStack ] ].
	one := self numberOf: aStack.
	other := self numberOf: anotherStack.
	key := one < other
		       ifTrue: [ (one bitShift: 30) + other ]
		       ifFalse: [ (other bitShift: 30) + one ].
	^ results at: key ifAbsentPut: [ self join: aStack with: anotherStack ]
]

{ #category : 'private' }
AntlrStackMerger >> mergeParent: aStack with: anotherStack [
	"The empty stack has no parent. Then both are nil."

	^ aStack ifNotNil: [ self merge: aStack with: anotherStack ]
]

{ #category : 'accessing' }
AntlrStackMerger >> merged [

	^ merged
]

{ #category : 'accessing' }
AntlrStackMerger >> numberOf: aStack [

	^ aStack number ifNil: [
			  aStack number: count.
			  count := count + 1.
			  count - 1 ]
]

{ #category : 'accessing' }
AntlrStackMerger >> results [

	^ results
]

{ #category : 'accessing' }
AntlrStackMerger >> root [

	^ root
]

{ #category : 'private' }
AntlrStackMerger >> stackWith: returnStates over: parents [

	| stack |
	returnStates size = 1 ifTrue: [ ^ parents first pushReturnTo: returnStates first ].
	stack := AntlrStack new
		         returnStates: returnStates;
		         parents: parents;
		         yourself.
	^ (merged like: stack) ifNil: [ merged add: stack ]
]

{ #category : 'accessing' }
AntlrStackMerger >> unknown [

	^ unknown
]
