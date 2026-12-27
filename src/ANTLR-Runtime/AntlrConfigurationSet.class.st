"
I hold the configurations of a prediction, in the order they were found. Two configurations that differ only in their stack become one, with a stack merged from both.

Internal representation
	configurations: my elements
	known: my elements by the number that stands for all but their stack. It is nil when I am complete.
	stacks: merges the stacks
	hasConditions: whether one of my elements has a condition
	leavesDecisionRule: whether one of my elements left the rule of the decision
"
Class {
	#name : 'AntlrConfigurationSet',
	#superclass : 'Object',
	#instVars : [
		'configurations',
		'known',
		'stacks',
		'hasConditions',
		'leavesDecisionRule'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'comparing' }
AntlrConfigurationSet >> = anObject [
	"One of us is new, so it can still tell where its elements are."

	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	leavesDecisionRule == anObject leavesDecisionRule ifFalse: [ ^ false ].
	configurations size = anObject size ifFalse: [ ^ false ].
	known ifNil: [ ^ anObject includesAllOf: self ].
	^ self includesAllOf: anObject
]

{ #category : 'adding' }
AntlrConfigurationSet >> add: aConfiguration [

	| key |
	aConfiguration condition isNone ifFalse: [ hasConditions := true ].
	aConfiguration outerDepth > 0 ifTrue: [ leavesDecisionRule := true ].
	key := aConfiguration key.
	(known at: key ifAbsent: [ nil ])
		ifNil: [
				known at: key put: aConfiguration.
				configurations addLast: aConfiguration ]
		ifNotNil: [ :existing | existing merge: aConfiguration with: stacks ]
]

{ #category : 'alternatives' }
AntlrConfigurationSet >> alternatives [
	"Answer a number with a bit for each alternative of my elements. The first one has the lowest bit."

	^ configurations inject: 0 into: [ :bits :each | bits bitOr: (1 bitShift: each alternative - 1) ]
]

{ #category : 'alternatives' }
AntlrConfigurationSet >> alternativesBy: aBlock [
	"Answer the alternatives of the elements for which aBlock answers the same number, for each such number."

	| groups |
	groups := AntlrNumberMap new.
	configurations do: [ :each |
			| key |
			key := aBlock value: each.
			groups at: key put: ((groups at: key ifAbsent: [ 0 ]) bitOr: (1 bitShift: each alternative - 1)) ].
	^ groups values
]

{ #category : 'accessing' }
AntlrConfigurationSet >> configurations [

	^ configurations
]

{ #category : 'alternatives' }
AntlrConfigurationSet >> conflictsBy: aStackMerger [
	"Answer the sets of alternatives that are at the same state with the same stack. More tokens cannot tell the alternatives of one set apart."

	^ self alternativesBy: [ :each | (each state number bitShift: 30) + (aStackMerger numberOf: each stack) ]
]

{ #category : 'enumerating' }
AntlrConfigurationSet >> do: aBlock [

	configurations do: aBlock
]

{ #category : 'adding' }
AntlrConfigurationSet >> freeze [
	"Forget what is only needed to add."

	known := nil.
	stacks := nil.
	configurations := configurations asArray
]

{ #category : 'accessing' }
AntlrConfigurationSet >> hasConditions [

	^ hasConditions
]

{ #category : 'testing' }
AntlrConfigurationSet >> hasRuleStop [

	^ configurations anySatisfy: [ :each | each state isRuleStop ]
]

{ #category : 'testing' }
AntlrConfigurationSet >> hasStateWithStacksFor: anAlternative [
	"Answer whether anAlternative is at one state with two different stacks. Then the two have different conditions."

	| found |
	found := IdentityDictionary new.
	^ configurations anySatisfy: [ :each |
		  each alternative = anAlternative and: [ (found at: each state ifAbsentPut: [ each stack ]) ~~ each stack ] ]
]

{ #category : 'comparing' }
AntlrConfigurationSet >> hash [
	"The order of my elements says nothing."

	^ configurations
		  inject: configurations size
		  into: [ :hash :each | hash bitXor: ((each key bitAnd: 16rFFFFFFFFFF) * 31 bitXor: each stack identityHash * 1021) ]
]

{ #category : 'testing' }
AntlrConfigurationSet >> includesAllOf: aConfigurationSet [

	known ifNil: [ ^ false ].
	^ aConfigurationSet configurations allSatisfy: [ :each |
			  | mine |
			  mine := known at: each key ifAbsent: [ nil ].
			  mine isNotNil and: [ mine isSameAs: each ] ]
]

{ #category : 'initialization' }
AntlrConfigurationSet >> initialize [

	super initialize.
	configurations := OrderedCollection new.
	known := AntlrNumberMap new.
	hasConditions := false.
	leavesDecisionRule := false
]

{ #category : 'testing' }
AntlrConfigurationSet >> isAtRuleStops [
	"Answer whether all my elements are at the end of a rule."

	^ configurations allSatisfy: [ :each | each state isRuleStop ]
]

{ #category : 'alternatives' }
AntlrConfigurationSet >> isConflictFinalFor: conflicts [
	"Answer whether it is no use to read more tokens without the full context: some alternatives are in conflict, and each state is there for more than one of them."

	^ (conflicts anySatisfy: [ :each | (each bitAnd: each - 1) > 0 ]) and: [
		  (self alternativesBy: [ :each | each state number ]) allSatisfy: [ :each | (each bitAnd: each - 1) > 0 ] ]
]

{ #category : 'testing' }
AntlrConfigurationSet >> isEmpty [

	^ configurations isEmpty
]

{ #category : 'accessing' }
AntlrConfigurationSet >> leavesDecisionRule [

	^ leavesDecisionRule
]

{ #category : 'comparing' }
AntlrConfigurationSet >> leavesDecisionRuleLike: aConfigurationSet [
	"Answer whether the same elements have left the rule of the decision. aConfigurationSet is equal to me, and I am new, so I can still tell where my elements are."

	^ aConfigurationSet configurations allSatisfy: [ :each |
		  (known at: each key ifAbsent: [ nil ]) hasLeftDecisionRule == each hasLeftDecisionRule ]
]

{ #category : 'printing' }
AntlrConfigurationSet >> printOn: aStream [

	aStream << '['.
	configurations do: [ :each | aStream print: each ] separatedBy: [ aStream << ', ' ].
	aStream << ']'
]

{ #category : 'accessing' }
AntlrConfigurationSet >> size [

	^ configurations size
]

{ #category : 'initialization' }
AntlrConfigurationSet >> stacks: aStackMerger [

	stacks := aStackMerger
]

{ #category : 'alternatives' }
AntlrConfigurationSet >> uniqueAlternative [
	"Answer the alternative that all my elements have, or nil."

	| alternative |
	alternative := configurations first alternative.
	^ (configurations allSatisfy: [ :each | each alternative = alternative ]) ifTrue: [ alternative ]
]
