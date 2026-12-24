"
I collect the characters that the elements of a set in a lexer rule stand for: literals, ranges and sets between brackets.

	AntlrCharacterSetCollector new
		log: aProblemLog;
		isCaseInsensitive: false;
		visit: aSetNode;
		set
"
Class {
	#name : 'AntlrCharacterSetCollector',
	#superclass : 'AntlrNodeVisitor',
	#instVars : [
		'set',
		'log',
		'isCaseInsensitive'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'adding' }
AntlrCharacterSetCollector >> add: aCodePoint at: aToken [

	self addRange: (AntlrCharacterRange from: aCodePoint to: aCodePoint) at: aToken
]

{ #category : 'adding' }
AntlrCharacterSetCollector >> addRange: aRange at: aToken [

	| ranges isReported |
	self warnAbout: aRange at: aToken.
	ranges := isCaseInsensitive
		          ifTrue: [ aRange inBothCases ]
		          ifFalse: [ { aRange } ].
	isReported := false.
	ranges do: [ :each |
			(isReported not and: [ set intersects: (AntlrIntervalSet from: each from to: each to) ]) ifTrue: [
					log warning: 180 at: aToken message: ('{1} is more than once in the set' format: { each }).
					isReported := true ].
			set addFrom: each from to: each to ]
]

{ #category : 'initialization' }
AntlrCharacterSetCollector >> initialize [

	super initialize.
	set := AntlrIntervalSet new.
	isCaseInsensitive := false
]

{ #category : 'accessing' }
AntlrCharacterSetCollector >> isCaseInsensitive: aBoolean [

	isCaseInsensitive := aBoolean
]

{ #category : 'accessing' }
AntlrCharacterSetCollector >> log: aLog [

	log := aLog
]

{ #category : 'private' }
AntlrCharacterSetCollector >> rangeOf: aRangeNode [
	"Answer the range, or nil when it is wrong."

	| ends |
	ends := {
		        aRangeNode from.
		        aRangeNode to } collect: [ :each |
			        each codePoint ifNil: [
					        self reportLongLiteral: each.
					        nil ] ].
	(ends includes: nil) ifTrue: [ ^ nil ].
	ends first <= ends last ifTrue: [ ^ AntlrCharacterRange from: ends first to: ends last ].
	log
		error: 174
		at: aRangeNode token
		message: ('the range {1}..{2} is empty: its first character comes after its last one' format: {
					 aRangeNode from text.
					 aRangeNode to text }).
	^ nil
]

{ #category : 'private' }
AntlrCharacterSetCollector >> reportLongLiteral: aLiteral [

	log error: 144 at: aLiteral token message: ('{1} is not one character, as a set or a range needs' format: { aLiteral text })
]

{ #category : 'accessing' }
AntlrCharacterSetCollector >> set [

	^ set
]

{ #category : 'visiting' }
AntlrCharacterSetCollector >> visitCharacterRange: aRange [

	| range |
	range := self rangeOf: aRange.
	range ifNotNil: [ self addRange: range at: aRange token ]
]

{ #category : 'visiting' }
AntlrCharacterSetCollector >> visitCharacterSet: aSetNode [

	set addAll: (AntlrCharacterSetReader new
			 log: log;
			 isCaseInsensitive: isCaseInsensitive;
			 read: aSetNode)
]

{ #category : 'visiting' }
AntlrCharacterSetCollector >> visitLiteral: aLiteral [

	aLiteral codePoint ifNil: [ self reportLongLiteral: aLiteral ] ifNotNil: [ :codePoint | self add: codePoint at: aLiteral token ]
]

{ #category : 'visiting' }
AntlrCharacterSetCollector >> visitToken: aToken [

	log error: 183 at: aToken token message: ('a set cannot have the rule {1}: write its characters' format: { aToken name })
]

{ #category : 'adding' }
AntlrCharacterSetCollector >> warnAbout: aRange at: aToken [

	aRange unexpectedCharacters ifNotEmpty: [ :characters |
			log warning: 185 at: aToken message: ('the range {1} also has the characters {2}' format: {
						 aRange.
						 characters }) ]
]
