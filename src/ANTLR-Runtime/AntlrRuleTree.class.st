"
I am the node of a rule. My children are what the rule matched, in the order of the source.

	tree ruleName. ""the rule""
	tree label. ""the name after # in the alternative that was taken, or nil""
	tree at: 'left'. ""what the label left = ... stands for""
	tree childrenNamed: 'expr'. ""the nodes of a rule""
	tree tokensNamed: 'ID'. ""the tokens of a type""

Internal representation
	rule: the parser rule
	children: my children
	invokingState: the number of the network state where I was called, or -1
	start: my first token
	stop: my last token. It comes before start when I matched nothing.
	alternative: the number of the alternative that was taken, or 0
	label: the label of this alternative, or nil
	values: what the labels stand for, and the values that the code of the grammar gave me
	error: the error that ended me too early, or nil
"
Class {
	#name : 'AntlrRuleTree',
	#superclass : 'AntlrParseTree',
	#instVars : [
		'rule',
		'children',
		'invokingState',
		'start',
		'stop',
		'alternative',
		'label',
		'values',
		'error'
	],
	#category : 'ANTLR-Runtime-Trees',
	#package : 'ANTLR-Runtime',
	#tag : 'Trees'
}

{ #category : 'visiting' }
AntlrRuleTree >> acceptVisitor: aVisitor [

	^ aVisitor dispatch: self
]

{ #category : 'adding' }
AntlrRuleTree >> addChild: aTree [

	children isEmpty ifTrue: [ children := OrderedCollection new: 4 ].
	children addLast: aTree.
	aTree parent: self
]

{ #category : 'accessing' }
AntlrRuleTree >> alternative [

	^ alternative
]

{ #category : 'accessing' }
AntlrRuleTree >> alternative: anObject [

	alternative := anObject
]

{ #category : 'accessing' }
AntlrRuleTree >> at: aName [
	"Answer what a label of the grammar stands for: a node, a token, or an array of them for a label with +=. Answer nil when nothing was matched for it. The values that the code of the grammar gave me are here too."

	| key |
	key := aName asString.
	values ifNotNil: [ values at: key ifPresent: [ :value | ^ value ] ].
	^ (rule isListLabel: key) ifTrue: [ #(  ) ]
]

{ #category : 'accessing' }
AntlrRuleTree >> at: aName add: anObject [

	^ self at: aName put: ((self at: aName) copyWith: anObject)
]

{ #category : 'accessing' }
AntlrRuleTree >> at: aName put: anObject [

	values ifNil: [ values := SmallDictionary new ].
	^ values at: aName asString put: anObject
]

{ #category : 'enumerating' }
AntlrRuleTree >> callersDo: aBlock [
	"Evaluate aBlock with the number of the network state where I was called, then the same for the rule that called me, and so on."

	| node |
	node := self.
	[ node isNotNil and: [ node invokingState >= 0 ] ] whileTrue: [
			aBlock value: node invokingState.
			node := node parent ]
]

{ #category : 'accessing' }
AntlrRuleTree >> childNamed: aRuleName [
	"Answer my first child that is a node of this rule, or nil."

	^ children detect: [ :each | each isRule and: [ each ruleName = aRuleName ] ] ifNone: [ nil ]
]

{ #category : 'accessing' }
AntlrRuleTree >> children [

	^ children
]

{ #category : 'accessing' }
AntlrRuleTree >> childrenNamed: aRuleName [
	"Answer my children that are nodes of this rule."

	^ children select: [ :each | each isRule and: [ each ruleName = aRuleName ] ]
]

{ #category : 'accessing' }
AntlrRuleTree >> error [

	^ error
]

{ #category : 'accessing' }
AntlrRuleTree >> error: anObject [

	error := anObject
]

{ #category : 'initialization' }
AntlrRuleTree >> initialize [

	super initialize.
	children := #(  ).
	invokingState := -1.
	alternative := 0
]

{ #category : 'accessing' }
AntlrRuleTree >> invokingState [

	^ invokingState
]

{ #category : 'accessing' }
AntlrRuleTree >> invokingState: anObject [

	invokingState := anObject
]

{ #category : 'testing' }
AntlrRuleTree >> isRule [

	^ true
]

{ #category : 'accessing' }
AntlrRuleTree >> label [

	^ label
]

{ #category : 'accessing' }
AntlrRuleTree >> label: anObject [

	label := anObject
]

{ #category : 'printing' }
AntlrRuleTree >> printNameOn: aStream [

	aStream << rule name
]

{ #category : 'printing' }
AntlrRuleTree >> printTreeOn: aStream [

	children ifEmpty: [ ^ self printNameOn: aStream ].
	aStream << '('.
	self printNameOn: aStream.
	children do: [ :each |
			aStream space.
			each printTreeOn: aStream ].
	aStream << ')'
]

{ #category : 'accessing' }
AntlrRuleTree >> rule [

	^ rule
]

{ #category : 'accessing' }
AntlrRuleTree >> rule: anObject [

	rule := anObject
]

{ #category : 'accessing' }
AntlrRuleTree >> ruleIndex [

	^ rule index
]

{ #category : 'accessing' }
AntlrRuleTree >> ruleName [

	^ rule name
]

{ #category : 'accessing' }
AntlrRuleTree >> rules [
	"Answer my children that are nodes of rules."

	^ children select: [ :each | each isRule ]
]

{ #category : 'accessing' }
AntlrRuleTree >> start [

	^ start
]

{ #category : 'accessing' }
AntlrRuleTree >> start: anObject [

	start := anObject
]

{ #category : 'accessing' }
AntlrRuleTree >> stop [

	^ stop
]

{ #category : 'accessing' }
AntlrRuleTree >> stop: anObject [

	stop := anObject
]

{ #category : 'visiting' }
AntlrRuleTree >> tellListener: aListener [

	aListener onEnter: self.
	children do: [ :each | each tellListener: aListener ].
	aListener onExit: self
]

{ #category : 'accessing' }
AntlrRuleTree >> tokenNamed: aTokenName [
	"Answer my first token of this type, or nil."

	^ (self tokensNamed: aTokenName) ifEmpty: [ nil ] ifNotEmpty: [ :found | found first ]
]

{ #category : 'accessing' }
AntlrRuleTree >> tokensNamed: aTokenName [
	"Answer my tokens of this type. A token without a name in the grammar has its text between quotes."

	| type |
	type := rule typeNamed: aTokenName.
	^ children select: [ :each | each isToken and: [ each type = type ] ] thenCollect: [ :each | each token ]
]

{ #category : 'accessing' }
AntlrRuleTree >> values [

	^ values
]
