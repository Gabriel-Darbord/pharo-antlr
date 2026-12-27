"
I am what a prediction knows after some tokens, and I am kept for the next predictions. I know the state after each token that was already seen.

Two states can differ only in this: which configurations have left the rule of the decision. They are variants of each other. ANTLR takes them for the same state, and keeps the one that it made first. They go on to the same alternatives, but after an error they can choose different ones. So each parser takes the variant that it met first. Then a text gives the same result as in a new parser of ANTLR, whatever was read before.

Internal representation
	number: my place among the states of the decision, from 0. Variants have the same number
	configurations: where the prediction can be
	types: the token types in targets, or nil when there is a place for each type
	targets: the next state for each token type. The end of the source has the first place.
	maxTokenType: the greatest token type
	prediction: the alternative to take, 0 when the tokens alone do not tell it, or nil when more tokens are needed
	conflict: a bit for each alternative that is still possible
	isFullContextNeeded: whether the rules around the decision must be looked at
	choices: associations from a condition to its alternative, when conditions decide, else nil
	variants: my variants and me, in the order they were found, or nil when I have none
	predictorNumber: the number of the last predictor that met me before my variants
"
Class {
	#name : 'AntlrPredictionState',
	#superclass : 'Object',
	#instVars : [
		'number',
		'configurations',
		'targets',
		'prediction',
		'conflict',
		'isFullContextNeeded',
		'choices',
		'types',
		'maxTokenType',
		'variants',
		'predictorNumber'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'comparing' }
AntlrPredictionState >> = anObject [
	"The state before the first token is never final. Another state can have the same configurations and be final, when the source ends there."

	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ self isFinal == anObject isFinal and: [ configurations = anObject configurations ]
]

{ #category : 'variants' }
AntlrPredictionState >> addVariant: aState [

	| all |
	all := (variants ifNil: [ { self } ]) copyWith: aState.
	all do: [ :each | each variants: all ]
]

{ #category : 'accessing' }
AntlrPredictionState >> choices [

	^ choices
]

{ #category : 'accessing' }
AntlrPredictionState >> choices: aCollection [
	"The tokens left more than one alternative, or one with a condition."

	choices := aCollection.
	prediction := 0
]

{ #category : 'accessing' }
AntlrPredictionState >> configurations [

	^ configurations
]

{ #category : 'accessing' }
AntlrPredictionState >> configurations: anObject [

	configurations := anObject
]

{ #category : 'initialization' }
AntlrPredictionState >> configurations: aConfigurationSet maxTokenType: anInteger [

	configurations := aConfigurationSet.
	maxTokenType := anInteger
]

{ #category : 'accessing' }
AntlrPredictionState >> conflict [

	^ conflict
]

{ #category : 'accessing' }
AntlrPredictionState >> conflict: anObject [

	conflict := anObject
]

{ #category : 'accessing' }
AntlrPredictionState >> firstInConflict [
	"Answer the number of the first alternative that is still possible."

	^ conflict lowBit
]

{ #category : 'comparing' }
AntlrPredictionState >> hash [

	^ configurations hash
]

{ #category : 'initialization' }
AntlrPredictionState >> initialize [

	super initialize.
	isFullContextNeeded := false.
	types := #(  ).
	targets := #(  )
]

{ #category : 'testing' }
AntlrPredictionState >> isFinal [
	"Answer whether more tokens would not help."

	^ prediction isNotNil
]

{ #category : 'accessing' }
AntlrPredictionState >> isFullContextNeeded [

	^ isFullContextNeeded
]

{ #category : 'changing' }
AntlrPredictionState >> needFullContext [

	isFullContextNeeded := true.
	prediction := 0
]

{ #category : 'accessing' }
AntlrPredictionState >> number [

	^ number
]

{ #category : 'accessing' }
AntlrPredictionState >> number: anObject [

	number := anObject
]

{ #category : 'accessing' }
AntlrPredictionState >> prediction [

	^ prediction
]

{ #category : 'accessing' }
AntlrPredictionState >> prediction: anObject [

	prediction := anObject
]

{ #category : 'accessing' }
AntlrPredictionState >> predictorNumber [

	^ predictorNumber
]

{ #category : 'printing' }
AntlrPredictionState >> printOn: aStream [
	"As ANTLR shows a state: a colon when it is final, and a hat when it needs the full context."

	self isFinal ifTrue: [ aStream << ':' ].
	aStream
		<< 's';
		print: number.
	isFullContextNeeded ifTrue: [ aStream << '^' ].
	self isFinal ifFalse: [ ^ self ].
	aStream << '=>'.
	choices ifNil: [ aStream print: self firstInConflict ] ifNotNil: [
			aStream << '['.
			choices
				do: [ :each |
						aStream
							<< '(';
							print: each key;
							<< ', ';
							print: each value;
							<< ')' ]
				separatedBy: [ aStream << ', ' ].
			aStream << ']' ]
]

{ #category : 'accessing' }
AntlrPredictionState >> targetFor: aTokenType [
	"Answer the state after a token, or nil when it is not known yet."

	types ifNil: [ ^ targets at: aTokenType + 2 ifAbsent: [ nil ] ].
	1 to: types size do: [ :index | (types at: index) = aTokenType ifTrue: [ ^ targets at: index ] ].
	^ nil
]

{ #category : 'accessing' }
AntlrPredictionState >> targetFor: aTokenType put: aState [
	"Most states know the way for a few tokens only. With more tokens I have a place for each type. The parser can meet a type that its grammar does not know. That is not worth a place."

	aTokenType <= maxTokenType ifFalse: [ ^ self ].
	(types isNotNil and: [ types size = 8 ]) ifTrue: [ self widen ].
	types ifNil: [ targets at: aTokenType + 2 put: aState ] ifNotNil: [
			targets := targets copyWith: aState.
			types := types copyWith: aTokenType ]
]

{ #category : 'enumerating' }
AntlrPredictionState >> targetsDo: aBlock [
	"Evaluate aBlock with each token type that is known, in order, and with the state after it."

	-1 to: maxTokenType do: [ :type | (self targetFor: type) ifNotNil: [ :target | aBlock value: type value: target ] ]
]

{ #category : 'variants' }
AntlrPredictionState >> variantLike: aState [
	"aState is new and equal to me. Answer the variant with no difference at all, or nil."

	^ (variants ifNil: [ { self } ])
		  detect: [ :each | aState configurations leavesDecisionRuleLike: each configurations ]
		  ifNone: [ nil ]
]

{ #category : 'variants' }
AntlrPredictionState >> variantMetBy: anInteger [
	"Answer the variant that the predictor with this number met first. When it has met none of us yet, this is me."

	predictorNumber = anInteger ifTrue: [ ^ self ].
	variants ifNotNil: [ variants detect: [ :each | each predictorNumber = anInteger ] ifFound: [ :each | ^ each ] ].
	predictorNumber := anInteger
]

{ #category : 'accessing' }
AntlrPredictionState >> variants [

	^ variants
]

{ #category : 'accessing' }
AntlrPredictionState >> variants: aCollection [

	variants := aCollection
]

{ #category : 'changing' }
AntlrPredictionState >> widen [
	"The end of the source has the type -1, so it gets the first place."

	| wide |
	wide := Array new: maxTokenType + 2.
	types with: targets do: [ :type :target | wide at: type + 2 put: target ].
	targets := wide.
	types := nil
]
